import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../core/utils/verse_selection.dart';
import '../../../data/models/verse.dart';
import 'verse_selection_bar.dart';
import 'verse_widget.dart';

class ReadingView extends ConsumerStatefulWidget {
  const ReadingView({super.key});

  @override
  ConsumerState<ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends ConsumerState<ReadingView> {
  final Map<int, GlobalKey> _verseKeys = {};
  final FocusNode _focusNode = FocusNode();
  int? _keysChapter;
  int? _keysBookId;
  int? _lastHandledFocusId;
  int? _scrollingForFocusId;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  GlobalKey _keyForVerse(int verse) {
    return _verseKeys.putIfAbsent(verse, GlobalKey.new);
  }

  void _resetKeysIfNeeded(int bookId, int chapter) {
    if (_keysBookId == bookId && _keysChapter == chapter) return;
    _verseKeys.clear();
    _keysBookId = bookId;
    _keysChapter = chapter;
    _scrollingForFocusId = null;
  }

  void _requestFocusScroll(int focusRequestId, int verseNumber) {
    if (focusRequestId == 0) return;
    if (_lastHandledFocusId == focusRequestId) return;
    if (_scrollingForFocusId == focusRequestId) return;
    _scrollingForFocusId = focusRequestId;
    _scrollToVerse(verseNumber, focusId: focusRequestId);
  }

  void _scrollToVerse(
    int verseNumber, {
    required int focusId,
    int attempt = 0,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollingForFocusId != focusId) return;

      final targetContext = _verseKeys[verseNumber]?.currentContext;
      if (targetContext == null) {
        if (attempt < 40) {
          _scrollToVerse(
            verseNumber,
            focusId: focusId,
            attempt: attempt + 1,
          );
        } else {
          _scrollingForFocusId = null;
        }
        return;
      }

      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.18,
      );
      _lastHandledFocusId = focusId;
      _scrollingForFocusId = null;
    });
  }

  Future<void> _copySelection(List<Verse> chapterVerses) async {
    final state = ref.read(readingStateProvider);
    final book = await ref.read(currentBookProvider.future);
    final selected = state.selectedVerses;
    final verses = chapterVerses
        .where((v) => selected.contains(v.verse))
        .map((v) => (number: v.verse, text: v.text))
        .toList();

    final text = VerseSelection.formatCopyText(
      bookName: book?.name,
      chapter: state.currentChapter,
      verses: verses,
    );

    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          verses.length > 1
              ? 'Скопировано стихов: ${verses.length}'
              : 'Текст скопирован',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chapterAsync = ref.watch(currentChapterProvider);
    final settings = ref.watch(settingsProvider);
    final readingState = ref.watch(readingStateProvider);
    final isDark = context.isDark;

    ref.listen(readingStateProvider, (prev, next) {
      if (prev?.focusRequestId == next.focusRequestId) return;
      _requestFocusScroll(next.focusRequestId, next.currentVerse);
    });

    ref.listen(currentChapterProvider, (prev, next) {
      next.whenData((_) {
        final state = ref.read(readingStateProvider);
        _requestFocusScroll(state.focusRequestId, state.currentVerse);
      });
    });

    return chapterAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: (chapter) {
        if (chapter.verses.isEmpty) {
          return _buildEmptyState(isDark);
        }

        _resetKeysIfNeeded(chapter.bookId, chapter.chapterNumber);

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyC, control: true): () {
              _copySelection(chapter.verses);
            },
            const SingleActivator(LogicalKeyboardKey.keyC, meta: true): () {
              _copySelection(chapter.verses);
            },
            const SingleActivator(LogicalKeyboardKey.arrowUp): () {
              ref.read(readingStateProvider.notifier).navigateAdjacentVerse(
                    delta: -1,
                    maxVerse: chapter.verses.length,
                  );
            },
            const SingleActivator(LogicalKeyboardKey.arrowDown): () {
              ref.read(readingStateProvider.notifier).navigateAdjacentVerse(
                    delta: 1,
                    maxVerse: chapter.verses.length,
                  );
            },
          },
          child: Focus(
            focusNode: _focusNode,
            autofocus: true,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.xxxl,
                      AppSpacing.xl,
                      AppSpacing.xxxl,
                      readingState.selectedVerses.length > 1
                          ? AppSpacing.xxxl * 2
                          : AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (settings.showChapterHeaders)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.xl),
                            child: Text(
                              'Глава ${chapter.chapterNumber}',
                              style: AppTextStyles.displaySmall.copyWith(
                                color: isDark
                                    ? AppColors.dark.textPrimary
                                    : AppColors.light.textPrimary,
                              ),
                            ),
                          ),
                        for (final verse in chapter.verses) ...[
                          VerseWidget(
                            key: _keyForVerse(verse.verse),
                            verse: verse,
                            chapterVerses: chapter.verses,
                            fontSize: settings.fontSize,
                            isDark: isDark,
                            showVerseNumber: settings.showVerseNumbers,
                            isSelected:
                                readingState.isVerseSelected(verse.verse),
                          ),
                          if (verse != chapter.verses.last)
                            const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpacing.lg,
                  child: Center(
                    child: VerseSelectionBar(chapterVerses: chapter.verses),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Ошибка загрузки',
              style: AppTextStyles.headingMedium.copyWith(
                color: isDark
                    ? AppColors.dark.textPrimary
                    : AppColors.light.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error.toString(),
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.dark.textSecondary
                    : AppColors.light.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book,
            size: 64,
            color: isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Выберите книгу',
            style: AppTextStyles.headingLarge.copyWith(
              color: isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Используйте боковую панель для навигации',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.dark.textSecondary
                  : AppColors.light.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
