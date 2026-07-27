import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../core/utils/verse_selection.dart';
import '../../../data/models/verse.dart';

class VerseSelectionBar extends ConsumerWidget {
  final List<Verse> chapterVerses;

  const VerseSelectionBar({
    super.key,
    required this.chapterVerses,
  });

  Future<void> _copy(BuildContext context, WidgetRef ref) async {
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
    if (!context.mounted) return;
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
  Widget build(BuildContext context, WidgetRef ref) {
    final readingState = ref.watch(readingStateProvider);
    final isDark = context.isDark;
    final count = readingState.selectedVerses.length;

    if (count <= 1) return const SizedBox.shrink();

    final span = VerseSelection.formatReference(
      readingState.currentChapter,
      readingState.selectedVerses,
    );

    return Material(
      elevation: 4,
      color: isDark ? AppColors.dark.surface : AppColors.light.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.library_books_outlined,
              size: AppSpacing.iconSizeMedium,
              color: AppColors.accentPrimary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Выбрано: $count  ·  $span',
              style: AppTextStyles.uiMedium.copyWith(
                color: isDark
                    ? AppColors.dark.textPrimary
                    : AppColors.light.textPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            TextButton.icon(
              onPressed: () => _copy(context, ref),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Копировать'),
            ),
            IconButton(
              tooltip: 'Сбросить выбор',
              onPressed: () {
                ref.read(readingStateProvider.notifier).clearVerseSelection();
              },
              icon: Icon(
                Icons.close,
                size: AppSpacing.iconSizeMedium,
                color: isDark ? AppColors.dark.icon : AppColors.light.icon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
