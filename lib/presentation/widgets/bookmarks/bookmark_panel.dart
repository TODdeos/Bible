import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/bible_books.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../data/models/bookmark.dart';

class BookmarkPanel extends ConsumerWidget {
  const BookmarkPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksState = ref.watch(bookmarksProvider);
    final isDark = context.isDark;

    return Container(
      width: AppSpacing.panelWidth,
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark.surface : AppColors.light.surface,
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(isDark, ref),
          Expanded(
            child: _buildBookmarksList(bookmarksState, isDark, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, WidgetRef ref) {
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
          Icon(
            Icons.bookmark,
            size: AppSpacing.iconSizeMedium,
            color: AppColors.accentPrimary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Закладки',
            style: AppTextStyles.headingSmall.copyWith(
              color: isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              Icons.close,
              size: AppSpacing.iconSizeMedium,
              color: isDark ? AppColors.dark.icon : AppColors.light.icon,
            ),
            onPressed: () {
              ref.read(bookmarksPanelProvider.notifier).state = false;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarksList(BookmarksState state, bool isDark, WidgetRef ref) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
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
              state.error!,
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.dark.textSecondary
                    : AppColors.light.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (state.bookmarks.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: state.bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = state.bookmarks[index];
        return _buildBookmarkItem(
          context: context,
          bookmark: bookmark,
          isDark: isDark,
          ref: ref,
        );
      },
    );
  }

  Widget _buildBookmarkItem({
    required BuildContext context,
    required Bookmark bookmark,
    required bool isDark,
    required WidgetRef ref,
  }) {
    final hasNote = bookmark.note != null && bookmark.note!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: () {
          ref.read(readingStateProvider.notifier).navigateToLocation(
                bookId: bookmark.bookId,
                chapter: bookmark.chapter,
                verse: bookmark.verse,
              );
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${BibleBooks.bookName(bookmark.bookId)} ${bookmark.chapter}:${bookmark.verse}',
                      style: AppTextStyles.uiSmall.copyWith(
                        color: AppColors.accentPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: hasNote ? 'Изменить заметку' : 'Добавить заметку',
                    icon: Icon(
                      hasNote ? Icons.edit_note : Icons.note_add_outlined,
                      size: AppSpacing.iconSizeSmall,
                      color: isDark
                          ? AppColors.dark.icon
                          : AppColors.light.icon,
                    ),
                    onPressed: () => _showNoteDialog(context, ref, bookmark),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                      maxWidth: 28,
                      maxHeight: 28,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Удалить',
                    icon: Icon(
                      Icons.delete_outline,
                      size: AppSpacing.iconSizeSmall,
                      color: AppColors.error,
                    ),
                    onPressed: () {
                      _showDeleteConfirmation(context, ref, bookmark);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                      maxWidth: 28,
                      maxHeight: 28,
                    ),
                  ),
                ],
              ),
              if (hasNote) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  bookmark.note!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.dark.textSecondary
                        : AppColors.light.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Text(
                _formatDate(bookmark.createdAt),
                style: AppTextStyles.caption.copyWith(
                  color: isDark
                      ? AppColors.dark.textSecondary
                      : AppColors.light.textSecondary,
                ),
              ),
            ],
          ),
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
            Icons.bookmark_border,
            size: 48,
            color: isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Нет закладок',
            style: AppTextStyles.headingMedium.copyWith(
              color: isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Наведите на стих и нажмите значок закладки',
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark
                  ? AppColors.dark.textSecondary
                  : AppColors.light.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showNoteDialog(
    BuildContext context,
    WidgetRef ref,
    Bookmark bookmark,
  ) async {
    final controller = TextEditingController(text: bookmark.note ?? '');
    final result = await showDialog<String?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Заметка · ${BibleBooks.bookName(bookmark.bookId)} ${bookmark.chapter}:${bookmark.verse}',
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 5,
            minLines: 3,
            decoration: const InputDecoration(
              hintText: 'Ваша заметка…',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            if ((bookmark.note ?? '').isNotEmpty)
              TextButton(
                onPressed: () => Navigator.of(context).pop(''),
                child: const Text(
                  'Очистить',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result == null || bookmark.id == null) return;
    await ref.read(bookmarksProvider.notifier).updateBookmarkNote(
          id: bookmark.id!,
          note: result.trim(),
        );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    Bookmark bookmark,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить закладку?'),
        content: const Text('Вы уверены, что хотите удалить эту закладку?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              ref.read(bookmarksProvider.notifier).deleteBookmark(bookmark.id!);
              Navigator.of(context).pop();
            },
            child: const Text(
              'Удалить',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${date.day}.${date.month}.${date.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'Только что';
    }
  }
}
