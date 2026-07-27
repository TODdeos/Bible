import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../core/utils/verse_selection.dart';
import '../../../data/models/translation.dart';
import 'go_to_dialog.dart';

class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readingState = ref.watch(readingStateProvider);
    final currentBook = ref.watch(currentBookProvider);
    final isDark = context.isDark;
    final isSidebarOpen = ref.watch(sidebarProvider);
    final primaryId = readingState.selectedTranslationIds.first;
    final primary = Translation.byId(primaryId);

    return Container(
      height: AppSpacing.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark.surface : AppColors.light.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.dark.border : AppColors.light.border,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!isSidebarOpen)
            IconButton(
              icon: Icon(
                Icons.menu,
                size: AppSpacing.iconSizeMedium,
                color: isDark ? AppColors.dark.icon : AppColors.light.icon,
              ),
              onPressed: () {
                ref.read(sidebarProvider.notifier).state = true;
              },
            ),
          currentBook.when(
            data: (book) => book != null
                ? Flexible(
                    child: Text(
                      book.name +
                          ' ' +
                          (readingState.selectedVerses.length > 1
                              ? VerseSelection.formatReference(
                                  readingState.currentChapter,
                                  readingState.selectedVerses,
                                )
                              : '${readingState.currentChapter}:${readingState.currentVerse}'),
                      style: AppTextStyles.headingMedium.copyWith(
                        color: isDark
                            ? AppColors.dark.textPrimary
                            : AppColors.light.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppSpacing.md),
          _TranslationSelector(
            current: primary,
            isDark: isDark,
            onSelected: (id) {
              ref.read(readingStateProvider.notifier).setPrimaryTranslation(id);
            },
          ),
          const Spacer(),
          Row(
            children: [
              _buildActionButton(
                icon: Icons.place_outlined,
                tooltip: 'Перейти (Ctrl+G)',
                isActive: false,
                isDark: isDark,
                onPressed: () => showGoToDialog(context, ref),
              ),
              _buildActionButton(
                icon: Icons.search,
                tooltip: 'Поиск (Ctrl+F)',
                isActive: ref.watch(searchPanelProvider),
                isDark: isDark,
                onPressed: () {
                  ref.read(searchPanelProvider.notifier).state =
                      !ref.read(searchPanelProvider.notifier).state;
                  if (ref.read(bookmarksPanelProvider.notifier).state) {
                    ref.read(bookmarksPanelProvider.notifier).state = false;
                  }
                },
              ),
              _buildActionButton(
                icon: Icons.view_column,
                tooltip: 'Параллельные переводы',
                isActive: readingState.isParallelMode,
                isDark: isDark,
                onPressed: () {
                  ref.read(readingStateProvider.notifier).toggleParallelMode();
                },
              ),
              _buildActionButton(
                icon: Icons.bookmark_border,
                tooltip: 'Закладки',
                isActive: ref.watch(bookmarksPanelProvider),
                isDark: isDark,
                onPressed: () {
                  ref.read(bookmarksPanelProvider.notifier).state =
                      !ref.read(bookmarksPanelProvider.notifier).state;
                  if (ref.read(searchPanelProvider.notifier).state) {
                    ref.read(searchPanelProvider.notifier).state = false;
                  }
                },
              ),
              _buildActionButton(
                icon: isDark ? Icons.light_mode : Icons.dark_mode,
                tooltip: 'Тема',
                isActive: false,
                isDark: isDark,
                onPressed: () {
                  ref
                      .read(settingsProvider.notifier)
                      .toggleTheme(currentlyDark: isDark);
                },
              ),
              _buildActionButton(
                icon: Icons.settings,
                tooltip: 'Настройки',
                isActive: false,
                isDark: isDark,
                onPressed: () => _showSettingsDialog(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required bool isActive,
    required bool isDark,
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: AppSpacing.iconSizeMedium,
        color: isActive
            ? AppColors.accentPrimary
            : (isDark ? AppColors.dark.icon : AppColors.light.icon),
      ),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: isActive
            ? AppColors.accentPrimary.withValues(alpha: 0.1)
            : Colors.transparent,
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(settingsProvider);

          return AlertDialog(
            title: const Text('Настройки'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Размер шрифта: ${settings.fontSize.round()}px'),
                Slider(
                  value: settings.fontSize,
                  min: 12,
                  max: 24,
                  divisions: 12,
                  onChanged: (value) {
                    ref.read(settingsProvider.notifier).setFontSize(value);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile(
                  title: const Text('Номера стихов'),
                  value: settings.showVerseNumbers,
                  onChanged: (_) {
                    ref.read(settingsProvider.notifier).toggleVerseNumbers();
                  },
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  title: const Text('Заголовки глав'),
                  value: settings.showChapterHeaders,
                  onChanged: (_) {
                    ref.read(settingsProvider.notifier).toggleChapterHeaders();
                  },
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Закрыть'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TranslationSelector extends StatelessWidget {
  final Translation? current;
  final bool isDark;
  final ValueChanged<int> onSelected;

  const _TranslationSelector({
    required this.current,
    required this.isDark,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final label = current?.abbreviate ?? '—';

    return PopupMenuButton<int>(
      tooltip: 'Перевод',
      initialValue: current?.id,
      onSelected: onSelected,
      offset: const Offset(0, 40),
      itemBuilder: (context) => [
        for (final t in Translation.defaultTranslations)
          PopupMenuItem(
            value: t.id,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: t.id == current?.id
                      ? Icon(
                          Icons.check,
                          size: AppSpacing.iconSizeSmall,
                          color: AppColors.accentPrimary,
                        )
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.abbreviate,
                        style: AppTextStyles.uiMedium.copyWith(
                          color: t.id == current?.id
                              ? AppColors.accentPrimary
                              : null,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        t.name,
                        style: AppTextStyles.caption.copyWith(
                          color: isDark
                              ? AppColors.dark.textSecondary
                              : AppColors.light.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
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
            Text(
              label,
              style: AppTextStyles.uiMedium.copyWith(
                color: AppColors.accentPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.arrow_drop_down,
              size: AppSpacing.iconSizeMedium,
              color: isDark ? AppColors.dark.icon : AppColors.light.icon,
            ),
          ],
        ),
      ),
    );
  }
}
