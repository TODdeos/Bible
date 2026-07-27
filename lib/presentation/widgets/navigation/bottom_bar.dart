import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/bible_books.dart';
import '../../../core/utils/theme_brightness.dart';

class BottomBar extends ConsumerWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readingState = ref.watch(readingStateProvider);
    final notifier = ref.read(readingStateProvider.notifier);
    final currentBook = ref.watch(currentBookProvider);
    final isDark = context.isDark;
    final canPrev = notifier.canNavigatePreviousChapter;
    final book = currentBook.valueOrNull;
    final maxChapter = book?.chaptersCount ?? 1;
    final canNextWithinBook = readingState.currentChapter < maxChapter;
    final bookIdx = BibleBooks.indexOfBook(readingState.currentBookId);
    final canNext = canNextWithinBook ||
        (bookIdx >= 0 && bookIdx < BibleBooks.allBooks.length - 1);

    return Container(
      height: AppSpacing.bottomBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark.surface : AppColors.light.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildNavButton(
            icon: Icons.chevron_left,
            label: 'Назад',
            isDark: isDark,
            onPressed: canPrev ? () => notifier.navigatePreviousChapter() : null,
          ),
          const Spacer(),
          currentBook.when(
            data: (book) => book != null
                ? Text(
                    'Глава ${readingState.currentChapter} из ${book.chaptersCount}',
                    style: AppTextStyles.uiMedium.copyWith(
                      color: isDark
                          ? AppColors.dark.textSecondary
                          : AppColors.light.textSecondary,
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const Spacer(),
          _buildNavButton(
            icon: Icons.chevron_right,
            label: 'Вперед',
            isDark: isDark,
            onPressed: canNext ? () => notifier.navigateNextChapter() : null,
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback? onPressed,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: AppSpacing.iconSizeMedium,
        color: onPressed != null
            ? (isDark
                ? AppColors.dark.textPrimary
                : AppColors.light.textPrimary)
            : (isDark
                ? AppColors.dark.textSecondary
                : AppColors.light.textSecondary),
      ),
      label: Text(
        label,
        style: AppTextStyles.uiMedium.copyWith(
          color: onPressed != null
              ? (isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary)
              : (isDark
                  ? AppColors.dark.textSecondary
                  : AppColors.light.textSecondary),
        ),
      ),
      style: TextButton.styleFrom(
        foregroundColor:
            isDark ? AppColors.dark.textPrimary : AppColors.light.textPrimary,
      ),
    );
  }
}
