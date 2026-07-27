import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/verse_selection.dart';
import '../../../data/models/bookmark.dart';
import '../../../data/models/verse.dart';

class VerseWidget extends ConsumerStatefulWidget {
  final Verse verse;
  final double fontSize;
  final bool isDark;
  final bool showVerseNumber;
  final bool isSelected;
  final List<Verse> chapterVerses;

  const VerseWidget({
    super.key,
    required this.verse,
    required this.fontSize,
    required this.isDark,
    required this.chapterVerses,
    this.showVerseNumber = true,
    this.isSelected = false,
  });

  @override
  ConsumerState<VerseWidget> createState() => _VerseWidgetState();
}

class _VerseWidgetState extends ConsumerState<VerseWidget> {
  bool _isHovered = false;

  bool get _isMultiModifier {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    return keys.contains(LogicalKeyboardKey.controlLeft) ||
        keys.contains(LogicalKeyboardKey.controlRight) ||
        keys.contains(LogicalKeyboardKey.metaLeft) ||
        keys.contains(LogicalKeyboardKey.metaRight);
  }

  bool get _isRangeModifier {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    return keys.contains(LogicalKeyboardKey.shiftLeft) ||
        keys.contains(LogicalKeyboardKey.shiftRight);
  }

  void _onTap() {
    final notifier = ref.read(readingStateProvider.notifier);
    if (_isRangeModifier) {
      notifier.selectVerseRange(widget.verse.verse);
    } else if (_isMultiModifier) {
      notifier.toggleVerseSelection(widget.verse.verse);
    } else {
      notifier.navigateToVerse(widget.verse.verse);
    }
  }

  Future<void> _copySelectedOrSingle() async {
    final state = ref.read(readingStateProvider);
    final book = await ref.read(currentBookProvider.future);
    final selected = state.selectedVerses;
    final versesToCopy = widget.chapterVerses
        .where((v) => selected.contains(v.verse))
        .map((v) => (number: v.verse, text: v.text))
        .toList();

    // Copy on a verse outside the selection → copy that verse only.
    final text = selected.contains(widget.verse.verse) && versesToCopy.length > 1
        ? VerseSelection.formatCopyText(
            bookName: book?.name,
            chapter: state.currentChapter,
            verses: versesToCopy,
          )
        : VerseSelection.formatCopyText(
            bookName: book?.name,
            chapter: widget.verse.chapter,
            verses: [(number: widget.verse.verse, text: widget.verse.text)],
          );

    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          versesToCopy.length > 1 && selected.contains(widget.verse.verse)
              ? 'Скопировано стихов: ${versesToCopy.length}'
              : 'Текст скопирован',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBookmarked = ref.watch(
      verseBookmarkProvider((
        bookId: widget.verse.bookId,
        chapter: widget.verse.chapter,
        verse: widget.verse.verse,
      )),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: _onTap,
        onLongPress: () {
          ref
              .read(readingStateProvider.notifier)
              .toggleVerseSelection(widget.verse.verse);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppColors.accentPrimary.withValues(alpha: 0.1)
                : _isHovered
                    ? (widget.isDark
                        ? AppColors.dark.surface
                        : AppColors.light.surface)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: widget.isSelected
                ? Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.35),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.showVerseNumber)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Text(
                        '${widget.verse.verse}',
                        style: AppTextStyles.verseNumber(isDark: widget.isDark),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      widget.verse.text,
                      style: AppTextStyles.bibleText(
                        fontSize: widget.fontSize,
                        isDark: widget.isDark,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.isSelected) ...[
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: EdgeInsets.only(
                    left: widget.showVerseNumber ? AppSpacing.lg : 0,
                  ),
                  child: _buildActionButtons(isBookmarked),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isBookmarked) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildActionButton(
          icon: Icons.copy,
          tooltip: 'Копировать',
          onPressed: _copySelectedOrSingle,
        ),
        _buildActionButton(
          icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          tooltip: isBookmarked ? 'Удалить закладку' : 'Добавить закладку',
          isActive: isBookmarked,
          onPressed: () async {
            final notifier = ref.read(bookmarksProvider.notifier);
            if (isBookmarked) {
              await notifier.deleteBookmarkAt(
                bookId: widget.verse.bookId,
                chapter: widget.verse.chapter,
                verse: widget.verse.verse,
              );
            } else {
              await notifier.addBookmark(
                bookId: widget.verse.bookId,
                chapter: widget.verse.chapter,
                verse: widget.verse.verse,
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Закладка добавлена'),
                  duration: const Duration(seconds: 3),
                  action: SnackBarAction(
                    label: 'Заметка',
                    onPressed: () async {
                      final bookmarks = ref.read(bookmarksProvider).bookmarks;
                      Bookmark? created;
                      for (final b in bookmarks) {
                        if (b.bookId == widget.verse.bookId &&
                            b.chapter == widget.verse.chapter &&
                            b.verse == widget.verse.verse) {
                          created = b;
                          break;
                        }
                      }
                      if (created?.id == null || !mounted) return;
                      final controller =
                          TextEditingController(text: created!.note ?? '');
                      final note = await showDialog<String>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Заметка к закладке'),
                          content: TextField(
                            controller: controller,
                            autofocus: true,
                            maxLines: 4,
                            minLines: 2,
                            decoration: const InputDecoration(
                              hintText: 'Ваша заметка…',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Отмена'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(context, controller.text),
                              child: const Text('Сохранить'),
                            ),
                          ],
                        ),
                      );
                      controller.dispose();
                      if (note == null) return;
                      await ref
                          .read(bookmarksProvider.notifier)
                          .updateBookmarkNote(
                            id: created.id!,
                            note: note.trim(),
                          );
                    },
                  ),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String tooltip,
    bool isActive = false,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(
          icon,
          size: AppSpacing.iconSizeSmall,
          color: isActive
              ? AppColors.accentPrimary
              : (widget.isDark ? AppColors.dark.icon : AppColors.light.icon),
        ),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: 28,
          minHeight: 28,
          maxWidth: 28,
          maxHeight: 28,
        ),
      ),
    );
  }
}
