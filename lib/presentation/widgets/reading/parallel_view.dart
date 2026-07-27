import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../data/models/translation.dart';
import '../../../data/models/verse.dart';
import '../../../domain/entities/reading_state.dart';

class ParallelView extends ConsumerStatefulWidget {
  const ParallelView({super.key});

  @override
  ConsumerState<ParallelView> createState() => _ParallelViewState();
}

class _ParallelViewState extends ConsumerState<ParallelView> {
  final List<ScrollController> _controllers = [];
  final List<VoidCallback> _listeners = [];
  bool _syncing = false;
  int _columnCount = 0;

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    for (var i = 0; i < _controllers.length; i++) {
      _controllers[i].removeListener(_listeners[i]);
      _controllers[i].dispose();
    }
    _controllers.clear();
    _listeners.clear();
  }

  void _ensureControllers(int count) {
    if (_columnCount == count && _controllers.length == count) return;

    final oldControllers = List<ScrollController>.from(_controllers);
    final oldListeners = List<VoidCallback>.from(_listeners);
    _controllers.clear();
    _listeners.clear();
    _columnCount = count;

    for (var i = 0; i < count; i++) {
      final controller = ScrollController();
      final index = i;
      void listener() => _onScroll(index);
      controller.addListener(listener);
      _controllers.add(controller);
      _listeners.add(listener);
    }

    // Dispose previous controllers after this frame (avoid dispose-during-build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var i = 0; i < oldControllers.length; i++) {
        oldControllers[i].removeListener(oldListeners[i]);
        oldControllers[i].dispose();
      }
    });
  }

  void _onScroll(int sourceIndex) {
    if (_syncing) return;
    final source = _controllers[sourceIndex];
    if (!source.hasClients) return;

    final max = source.position.maxScrollExtent;
    final ratio = max <= 0 ? 0.0 : (source.offset / max).clamp(0.0, 1.0);

    _syncing = true;
    for (var i = 0; i < _controllers.length; i++) {
      if (i == sourceIndex) continue;
      final other = _controllers[i];
      if (!other.hasClients) continue;
      final target = ratio * other.position.maxScrollExtent;
      if ((other.offset - target).abs() > 0.5) {
        other.jumpTo(target);
      }
    }
    _syncing = false;
  }

  @override
  Widget build(BuildContext context) {
    final parallelAsync = ref.watch(parallelVersesProvider);
    final settings = ref.watch(settingsProvider);
    final readingState = ref.watch(readingStateProvider);
    final isDark = context.isDark;

    return Row(
      children: [
        Expanded(
          child: parallelAsync.when(
            data: (verses) {
              if (verses.isEmpty) {
                return _buildEmptyState(isDark);
              }

              final groupedVerses = <int, List<Verse>>{};
              for (final verse in verses) {
                groupedVerses.putIfAbsent(verse.verse, () => []).add(verse);
              }

              final translationCount =
                  readingState.selectedTranslationIds.length;
              _ensureControllers(translationCount);

              return Row(
                children: [
                  for (int i = 0; i < translationCount; i++)
                    Expanded(
                      child: _buildTranslationColumn(
                        verses: groupedVerses,
                        translationIndex: i,
                        translationId:
                            readingState.selectedTranslationIds[i],
                        fontSize: settings.fontSize,
                        isDark: isDark,
                        showVerseNumbers: settings.showVerseNumbers,
                        selectedVerses: readingState.selectedVerses,
                        scrollController: _controllers[i],
                      ),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('Ошибка: $error'),
            ),
          ),
        ),
        _buildTranslationSelector(
          ref: ref,
          readingState: readingState,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildTranslationColumn({
    required Map<int, List<Verse>> verses,
    required int translationIndex,
    required int translationId,
    required double fontSize,
    required bool isDark,
    required bool showVerseNumbers,
    required Set<int> selectedVerses,
    required ScrollController scrollController,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: translationIndex > 0
            ? Border(
                left: BorderSide(
                  color: isDark ? AppColors.dark.border : AppColors.light.border,
                ),
              )
            : null,
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                Translation.byId(translationId)?.name ??
                    'Перевод $translationId',
                style: AppTextStyles.uiMedium.copyWith(
                  color: AppColors.accentPrimary,
                ),
              ),
            ),
            for (final entry in verses.entries) ...[
              _buildMatchedVerse(
                versesForNumber: entry.value,
                translationId: translationId,
                fontSize: fontSize,
                isDark: isDark,
                showVerseNumbers: showVerseNumbers,
                isHighlighted: selectedVerses.contains(entry.key),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMatchedVerse({
    required List<Verse> versesForNumber,
    required int translationId,
    required double fontSize,
    required bool isDark,
    required bool showVerseNumbers,
    required bool isHighlighted,
  }) {
    Verse? match;
    for (final v in versesForNumber) {
      if (v.translationId == translationId) {
        match = v;
        break;
      }
    }
    if (match == null) return const SizedBox.shrink();
    return _buildVerse(
      verse: match,
      fontSize: fontSize,
      isDark: isDark,
      showVerseNumber: showVerseNumbers,
      isHighlighted: isHighlighted,
    );
  }

  Widget _buildVerse({
    required Verse verse,
    required double fontSize,
    required bool isDark,
    required bool showVerseNumber,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.accentPrimary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showVerseNumber)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Text(
                '${verse.verse}',
                style: AppTextStyles.verseNumber(isDark: isDark),
              ),
            ),
          Expanded(
            child: Text(
              verse.text,
              style: AppTextStyles.bibleText(
                fontSize: fontSize,
                isDark: isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationSelector({
    required WidgetRef ref,
    required ReadingState readingState,
    required bool isDark,
  }) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'Переводы',
              style: AppTextStyles.headingSmall.copyWith(
                color: isDark
                    ? AppColors.dark.textPrimary
                    : AppColors.light.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              children: [
                for (final option in Translation.defaultTranslations)
                  _buildTranslationOption(
                    translationId: option.id,
                    name: option.name,
                    abbreviate: option.abbreviate,
                    isSelected: readingState.selectedTranslationIds
                        .contains(option.id),
                    isDark: isDark,
                    onTap: () {
                      _toggleTranslation(ref, readingState, option.id);
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  ref.read(readingStateProvider.notifier).toggleParallelMode();
                },
                child: const Text('Закрыть'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleTranslation(
    WidgetRef ref,
    ReadingState readingState,
    int translationId,
  ) {
    final notifier = ref.read(readingStateProvider.notifier);
    if (readingState.selectedTranslationIds.contains(translationId)) {
      notifier.removeTranslation(translationId);
    } else {
      notifier.addTranslation(translationId);
    }
  }

  Widget _buildTranslationOption({
    required int translationId,
    required String name,
    required String abbreviate,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        isSelected ? Icons.check_circle : Icons.circle_outlined,
        size: AppSpacing.iconSizeMedium,
        color: isSelected
            ? AppColors.accentPrimary
            : (isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary),
      ),
      title: Text(
        name,
        style: AppTextStyles.uiMedium.copyWith(
          color: isSelected
              ? AppColors.accentPrimary
              : (isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      subtitle: Text(
        abbreviate,
        style: AppTextStyles.caption.copyWith(
          color: isDark
              ? AppColors.dark.textSecondary
              : AppColors.light.textSecondary,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppColors.accentPrimary.withValues(alpha: 0.08),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      dense: true,
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.view_column,
            size: 64,
            color: isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Выберите переводы',
            style: AppTextStyles.headingLarge.copyWith(
              color: isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Используйте панель справа для выбора переводов для сравнения',
            style: AppTextStyles.bodyMedium.copyWith(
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
}
