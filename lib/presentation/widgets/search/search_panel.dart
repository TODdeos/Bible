import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/search_provider.dart';
import '../../providers/reading_provider.dart';
import '../../providers/settings_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/bible_books.dart';
import '../../../core/utils/reference_parser.dart';
import '../../../core/utils/text_search.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../../data/models/translation.dart';
import '../../../data/models/verse.dart';

class SearchPanel extends ConsumerStatefulWidget {
  const SearchPanel({super.key});

  @override
  ConsumerState<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends ConsumerState<SearchPanel> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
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
          _buildHeader(isDark),
          _buildSearchInput(isDark),
          _buildScopeToggle(searchState, isDark),
          Expanded(
            child: _buildResults(searchState, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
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
            Icons.search,
            size: AppSpacing.iconSizeMedium,
            color: AppColors.accentPrimary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Поиск',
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
              ref.read(searchPanelProvider.notifier).state = false;
              ref.read(searchProvider.notifier).clearSearch();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        decoration: InputDecoration(
          hintText: 'Быт 4:3, Псалом 140:1 или текст...',
          hintStyle: AppTextStyles.bodySmall.copyWith(
            color: isDark
                ? AppColors.dark.textSecondary
                : AppColors.light.textSecondary,
          ),
          prefixIcon: Icon(
            Icons.search,
            size: AppSpacing.iconSizeMedium,
            color: isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close,
                    size: AppSpacing.iconSizeSmall,
                    color: isDark
                        ? AppColors.dark.iconSecondary
                        : AppColors.light.iconSecondary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchProvider.notifier).clearSearch();
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: isDark ? AppColors.dark.background : AppColors.n100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        style: AppTextStyles.bodyMedium.copyWith(
          color: isDark
              ? AppColors.dark.textPrimary
              : AppColors.light.textPrimary,
        ),
        onChanged: (value) {
          ref.read(searchProvider.notifier).search(value);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildScopeToggle(SearchState searchState, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          _scopeChip(
            label: 'Текущий',
            selected: !searchState.searchAllTranslations,
            isDark: isDark,
            onTap: () => ref
                .read(searchProvider.notifier)
                .setSearchAllTranslations(false),
          ),
          const SizedBox(width: AppSpacing.sm),
          _scopeChip(
            label: 'Все переводы',
            selected: searchState.searchAllTranslations,
            isDark: isDark,
            onTap: () => ref
                .read(searchProvider.notifier)
                .setSearchAllTranslations(true),
          ),
        ],
      ),
    );
  }

  Widget _scopeChip({
    required String label,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.accentPrimary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.accentPrimary,
      labelStyle: AppTextStyles.uiSmall.copyWith(
        color: selected
            ? AppColors.accentPrimary
            : (isDark
                ? AppColors.dark.textSecondary
                : AppColors.light.textSecondary),
      ),
      side: BorderSide(
        color: selected
            ? AppColors.accentPrimary.withValues(alpha: 0.4)
            : (isDark ? AppColors.dark.border : AppColors.light.border),
      ),
      backgroundColor: Colors.transparent,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildResults(SearchState searchState, bool isDark) {
    if (searchState.query.isEmpty) {
      return _buildEmptyState(
        icon: Icons.search,
        title: 'Введите запрос',
        subtitle:
            'Место: Быт 4:3, ИсНав 4:4, Пс 140:1\nили поиск по тексту стихов',
        isDark: isDark,
      );
    }

    if (searchState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (searchState.error != null) {
      return _buildEmptyState(
        icon: Icons.error_outline,
        title: 'Ошибка поиска',
        subtitle: searchState.error!,
        isDark: isDark,
      );
    }

    if (searchState.results.isEmpty) {
      return _buildEmptyState(
        icon: Icons.search_off,
        title: 'Ничего не найдено',
        subtitle: 'Попробуйте другой запрос или смените область поиска',
        isDark: isDark,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      itemCount: searchState.results.length,
      itemBuilder: (context, index) {
        final verse = searchState.results[index];
        return _buildSearchResult(
          verse,
          searchState.query,
          isDark,
          showTranslation: searchState.searchAllTranslations,
        );
      },
    );
  }

  Widget _buildSearchResult(
    Verse verse,
    String query,
    bool isDark, {
    required bool showTranslation,
  }) {
    final bookName = BibleBooks.bookName(verse.bookId);
    final isReference = ReferenceParser.parse(query) != null;
    final abbreviate = _translationAbbreviate(verse.translationId);
    final title = showTranslation
        ? '$bookName ${verse.chapter}:${verse.verse} · $abbreviate'
        : '$bookName ${verse.chapter}:${verse.verse}';

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: () {
          ref.read(readingStateProvider.notifier).navigateToLocation(
                bookId: verse.bookId,
                chapter: verse.chapter,
                verse: verse.verse,
              );
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.uiSmall.copyWith(
                  color: AppColors.accentPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (isReference)
                Text(
                  verse.text,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.dark.textPrimary
                        : AppColors.light.textPrimary,
                  ),
                )
              else
                _highlightText(verse.text, query, isDark),
            ],
          ),
        ),
      ),
    );
  }

  String _translationAbbreviate(int translationId) {
    for (final t in Translation.defaultTranslations) {
      if (t.id == translationId) return t.abbreviate;
    }
    return 'T$translationId';
  }

  Widget _highlightText(String text, String query, bool isDark) {
    final baseStyle = AppTextStyles.bodySmall.copyWith(
      color: isDark ? AppColors.dark.textPrimary : AppColors.light.textPrimary,
    );

    if (query.trim().isEmpty) {
      return Text(text, style: baseStyle);
    }

    final ranges = TextSearch.highlightRanges(text, query);
    if (ranges.isEmpty) {
      return Text(text, style: baseStyle);
    }

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final range in ranges) {
      if (range.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, range.start)));
      }
      spans.add(TextSpan(
        text: text.substring(range.start, range.end),
        style: TextStyle(
          backgroundColor: AppColors.accentPrimary.withValues(alpha: 0.3),
          color: isDark
              ? AppColors.dark.textPrimary
              : AppColors.light.textPrimary,
        ),
      ));
      cursor = range.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return RichText(
      text: TextSpan(children: spans, style: baseStyle),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: isDark
                ? AppColors.dark.iconSecondary
                : AppColors.light.iconSecondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: AppTextStyles.headingMedium.copyWith(
              color: isDark
                  ? AppColors.dark.textPrimary
                  : AppColors.light.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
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
}
