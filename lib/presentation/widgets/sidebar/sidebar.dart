import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/bible_books.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../data/models/book.dart';

class Sidebar extends ConsumerStatefulWidget {
  const Sidebar({super.key});

  @override
  ConsumerState<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<Sidebar> {
  int? selectedTestament;
  int? selectedCategory;
  bool _recentExpanded = false;

  /// When set, sidebar shows chapter picker for this book.
  Book? _chapterBook;

  /// Controls slide direction: true = books → chapters.
  bool _forwardToChapters = true;

  void _openChapters(Book book) {
    setState(() {
      _forwardToChapters = true;
      _chapterBook = book;
    });
  }

  void _backToBooks() {
    setState(() {
      _forwardToChapters = false;
      _chapterBook = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksProvider);
    final isDark = context.isDark;

    return Container(
      width: AppSpacing.sidebarWidth,
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark.surface : AppColors.light.surface,
        border: Border(
          right: BorderSide(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(isDark),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 340),
              reverseDuration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: Offset(_forwardToChapters ? 0.16 : -0.16, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                ));

                return FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                    reverseCurve: Curves.easeIn,
                  ),
                  child: SlideTransition(
                    position: slide,
                    child: child,
                  ),
                );
              },
              child: _chapterBook != null
                  ? KeyedSubtree(
                      key: ValueKey('chapters-${_chapterBook!.id}'),
                      child: _buildChapterPicker(_chapterBook!, isDark),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('books'),
                      child: booksAsync.when(
                        data: (books) => _buildBooksList(books, isDark),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Center(
                          child: Text('Ошибка: $error'),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final pickingChapters = _chapterBook != null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
                  child: child,
                ),
              );
            },
            child: pickingChapters
                ? IconButton(
                    key: const ValueKey('back'),
                    tooltip: 'К книгам',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: Icon(
                      Icons.arrow_back,
                      size: AppSpacing.iconSizeMedium,
                      color: isDark ? AppColors.dark.icon : AppColors.light.icon,
                    ),
                    onPressed: _backToBooks,
                  )
                : Icon(
                    key: const ValueKey('logo'),
                    Icons.menu_book,
                    size: AppSpacing.iconSizeLarge,
                    color: AppColors.accentPrimary,
                  ),
          ),
          if (!pickingChapters) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                pickingChapters ? _chapterBook!.name : 'Bibble',
                key: ValueKey(
                  pickingChapters ? 'title-${_chapterBook!.id}' : 'title-home',
                ),
                style: AppTextStyles.headingMedium.copyWith(
                  color: isDark
                      ? AppColors.dark.textPrimary
                      : AppColors.light.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.menu_open,
              size: AppSpacing.iconSizeMedium,
              color: isDark ? AppColors.dark.icon : AppColors.light.icon,
            ),
            onPressed: () {
              ref.read(sidebarProvider.notifier).state = false;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChapterPicker(Book book, bool isDark) {
    final readingState = ref.watch(readingStateProvider);
    final currentChapter = readingState.currentBookId == book.id
        ? readingState.currentChapter
        : null;
    final chaptersCount =
        ref.watch(chaptersCountProvider(book.id)).valueOrNull ??
            book.chaptersCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            'Выберите главу',
            style: AppTextStyles.uiSmall.copyWith(
              color: isDark
                  ? AppColors.dark.textSecondary
                  : AppColors.light.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.15,
            ),
            itemCount: chaptersCount,
            itemBuilder: (context, index) {
              final chapter = index + 1;
              final isSelected = currentChapter == chapter;
              final delayMs = 40 + (index % 16) * 18;

              return TweenAnimationBuilder<double>(
                key: ValueKey('ch-$chapter-${book.id}'),
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 280 + delayMs),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - value)),
                      child: Transform.scale(
                        scale: 0.92 + 0.08 * value,
                        child: child,
                      ),
                    ),
                  );
                },
                child: _ChapterCell(
                  chapter: chapter,
                  isSelected: isSelected,
                  isDark: isDark,
                  onTap: () {
                    ref.read(readingStateProvider.notifier).navigateToLocation(
                          bookId: book.id,
                          chapter: chapter,
                          verse: 1,
                        );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBooksList(List<Book> books, bool isDark) {
    final oldTestament = books.where((b) => b.testament == 0).toList();
    final newTestament = books.where((b) => b.testament == 1).toList();
    final historyAsync = ref.watch(readingHistoryProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        historyAsync.when(
          data: (entries) => entries.isEmpty
              ? const SizedBox.shrink()
              : _buildRecentSection(entries, isDark),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        _buildTestamentSection(
          title: 'Ветхий Завет',
          books: oldTestament,
          isDark: isDark,
          isExpanded: selectedTestament == 0,
          onTap: () {
            setState(() {
              selectedTestament = selectedTestament == 0 ? null : 0;
              selectedCategory = null;
            });
          },
        ),
        _buildTestamentSection(
          title: 'Новый Завет',
          books: newTestament,
          isDark: isDark,
          isExpanded: selectedTestament == 1,
          onTap: () {
            setState(() {
              selectedTestament = selectedTestament == 1 ? null : 1;
              selectedCategory = null;
            });
          },
        ),
      ],
    );
  }

  Widget _buildRecentSection(List<ReadingHistoryEntry> entries, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() => _recentExpanded = !_recentExpanded);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(
                  _recentExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_right,
                  size: AppSpacing.iconSizeSmall,
                  color: isDark
                      ? AppColors.dark.iconSecondary
                      : AppColors.light.iconSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Недавние',
                    style: AppTextStyles.uiMedium.copyWith(
                      color: isDark
                          ? AppColors.dark.textSecondary
                          : AppColors.light.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_recentExpanded) ...[
          for (final entry in entries.take(8))
            _buildRecentItem(entry: entry, isDark: isDark),
        ],
        Divider(
          height: AppSpacing.lg,
          color: isDark ? AppColors.dark.border : AppColors.light.border,
        ),
      ],
    );
  }

  Widget _buildRecentItem({
    required ReadingHistoryEntry entry,
    required bool isDark,
  }) {
    final reading = ref.watch(readingStateProvider);
    final isCurrent = reading.currentBookId == entry.bookId &&
        reading.currentChapter == entry.chapter;

    return InkWell(
      onTap: () {
        ref.read(readingStateProvider.notifier).navigateToLocation(
              bookId: entry.bookId,
              chapter: entry.chapter,
              verse: entry.verse,
            );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        color: isCurrent
            ? AppColors.accentPrimary.withValues(alpha: 0.08)
            : Colors.transparent,
        child: Row(
          children: [
            Icon(
              Icons.history,
              size: AppSpacing.iconSizeSmall,
              color: isCurrent
                  ? AppColors.accentPrimary
                  : (isDark
                      ? AppColors.dark.iconSecondary
                      : AppColors.light.iconSecondary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '${BibleBooks.bookName(entry.bookId)} ${entry.chapter}:${entry.verse}',
                style: AppTextStyles.uiSmall.copyWith(
                  color: isCurrent
                      ? AppColors.accentPrimary
                      : (isDark
                          ? AppColors.dark.textPrimary
                          : AppColors.light.textPrimary),
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestamentSection({
    required String title,
    required List<Book> books,
    required bool isDark,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    final categories = <int, List<Book>>{};
    for (final book in books) {
      categories.putIfAbsent(book.category, () => []).add(book);
    }

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_right,
                  size: AppSpacing.iconSizeSmall,
                  color: isDark
                      ? AppColors.dark.iconSecondary
                      : AppColors.light.iconSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  title,
                  style: AppTextStyles.uiMedium.copyWith(
                    color: isDark
                        ? AppColors.dark.textSecondary
                        : AppColors.light.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          for (final entry in categories.entries)
            _buildCategorySection(
              category: entry.key,
              books: entry.value,
              isDark: isDark,
            ),
        ],
      ],
    );
  }

  Widget _buildCategorySection({
    required int category,
    required List<Book> books,
    required bool isDark,
  }) {
    if (books.isEmpty) return const SizedBox.shrink();

    final categoryName = books.first.categoryName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            categoryName,
            style: AppTextStyles.caption.copyWith(
              color: isDark
                  ? AppColors.dark.textSecondary
                  : AppColors.light.textSecondary,
            ),
          ),
        ),
        for (final book in books) _buildBookItem(book: book, isDark: isDark),
      ],
    );
  }

  Widget _buildBookItem({
    required Book book,
    required bool isDark,
  }) {
    final readingState = ref.watch(readingStateProvider);
    final isSelected = readingState.currentBookId == book.id;

    return InkWell(
      onTap: () {
        if (book.chaptersCount <= 1) {
          ref.read(readingStateProvider.notifier).navigateToLocation(
                bookId: book.id,
                chapter: 1,
                verse: 1,
              );
          return;
        }
        _openChapters(book);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.sm,
        ),
        color: isSelected
            ? AppColors.accentPrimary.withValues(alpha: 0.1)
            : Colors.transparent,
        child: Row(
          children: [
            if (isSelected)
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.accentPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            if (isSelected) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                book.name,
                style: AppTextStyles.uiMedium.copyWith(
                  color: isSelected
                      ? AppColors.accentPrimary
                      : (isDark
                          ? AppColors.dark.textPrimary
                          : AppColors.light.textPrimary),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              book.abbreviate,
              style: AppTextStyles.caption.copyWith(
                color: isDark
                    ? AppColors.dark.textSecondary
                    : AppColors.light.textSecondary,
              ),
            ),
            if (book.chaptersCount > 1) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                size: AppSpacing.iconSizeSmall,
                color: isDark
                    ? AppColors.dark.iconSecondary
                    : AppColors.light.iconSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChapterCell extends StatelessWidget {
  final int chapter;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _ChapterCell({
    required this.chapter,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.accentPrimary
          : (isDark ? AppColors.dark.background : AppColors.n100),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Center(
          child: Text(
            '$chapter',
            style: AppTextStyles.uiMedium.copyWith(
              color: isSelected
                  ? Colors.white
                  : (isDark
                      ? AppColors.dark.textPrimary
                      : AppColors.light.textPrimary),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}


