import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_style_tokens.dart';
import '../../../core/widgets/elara_icons.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_summary_tile.dart';

/// Organic Minimalist offline word explorer with borderless tonal search,
/// curated collections, difficulty pills, A–Z index, and race-safe paginated
/// SQLite queries.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  static const int _pageSize = 25;
  static const List<String> _alphabet = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
  ];

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  String _query = '';
  String? _selectedCategoryId;
  DifficultyLevel? _selectedDifficulty;
  String? _selectedLetter;

  final List<WordSummaryModel> _words = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String? _loadMoreError;
  int _requestGen = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadInitial();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _loadingMore || _loading || _loadMoreError != null) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      _loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      final next = value.trim();
      if (next == _query) return;
      setState(() => _query = next);
      _loadInitial();
    });
  }

  void _clearSearchText() {
    _debounce?.cancel();
    _searchController.clear();
    if (_query.isEmpty) {
      setState(() {});
      return;
    }
    setState(() => _query = '');
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    if (!mounted) return;
    final gen = ++_requestGen;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _loadMoreError = null;
      _hasMore = true;
    });
    try {
      // Request `_pageSize + 1` rows so `_hasMore` is exact (no false "25+ words").
      final fetched = await ref.read(vocabularyRepositoryProvider).searchWords(
            query: _query,
            categoryId: _selectedCategoryId,
            difficulty: _selectedDifficulty,
            startsWithLetter: _selectedLetter,
            limit: _pageSize + 1,
            offset: 0,
          );
      if (!mounted || gen != _requestGen) return;
      final hasMore = fetched.length > _pageSize;
      final page = hasMore ? fetched.sublist(0, _pageSize) : fetched;
      setState(() {
        _words
          ..clear()
          ..addAll(page);
        _hasMore = hasMore;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || gen != _requestGen) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!mounted || _loadingMore || !_hasMore) return;
    final gen = _requestGen;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final fetched = await ref.read(vocabularyRepositoryProvider).searchWords(
            query: _query,
            categoryId: _selectedCategoryId,
            difficulty: _selectedDifficulty,
            startsWithLetter: _selectedLetter,
            limit: _pageSize + 1,
            offset: _words.length,
          );
      if (!mounted || gen != _requestGen) return;
      final hasMore = fetched.length > _pageSize;
      final page = hasMore ? fetched.sublist(0, _pageSize) : fetched;
      setState(() {
        _words.addAll(page);
        _hasMore = hasMore;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || gen != _requestGen) return;
      setState(() {
        _loadingMore = false;
        _loadMoreError = 'Could not load more words.';
      });
    }
  }

  Future<void> _toggleBookmark(WordSummaryModel word) async {
    HapticFeedback.selectionClick();
    try {
      final saved =
          await ref.read(bookmarkRepositoryProvider).toggleBookmark(word.id);
      if (!mounted) return;
      setState(() {
        final idx = _words.indexWhere((w) => w.id == word.id);
        if (idx != -1) {
          _words[idx] = _words[idx].copyWith(isBookmarked: saved);
        }
      });
      bumpDataRefresh(ref);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update bookmark. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  void _clearFilters() {
    HapticFeedback.selectionClick();
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategoryId = null;
      _selectedDifficulty = null;
      _selectedLetter = null;
    });
    _loadInitial();
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _selectedCategoryId != null ||
      _selectedDifficulty != null ||
      _selectedLetter != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final categoriesAsync = ref.watch(categoriesProvider);

    // Reload Explore ONLY when the underlying word/category catalog actually
    // changes (sync/seed), preserving pagination and scroll on bookmark taps.
    ref.listen<AsyncValue<int>>(catalogRefreshTickProvider, (prev, next) {
      if (prev?.valueOrNull != null &&
          next.valueOrNull != null &&
          prev!.valueOrNull != next.valueOrNull) {
        _loadInitial();
      }
    });

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final collectionCardHeight = (108 * textScale.clamp(1.0, 1.45)).ceilToDouble();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explore',
                            style: context.textTheme.displayMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Curated offline dictionary & collections',
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: colors.surfaceLow,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        onPressed: () => context.push(AppRoutes.bookmarks),
                        icon: const Icon(Icons.bookmarks_outlined, size: 20),
                        tooltip: 'Saved bookmarks',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Borderless tonal search pill
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search words or meanings…',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 8),
                      child: ElaraIcon(
                        ElaraIconId.search,
                        size: 20,
                        color: colors.primary,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: _clearSearchText,
                            icon: ElaraIcon(
                              ElaraIconId.close,
                              size: 18,
                              color: colors.textSecondary,
                            ),
                            tooltip: 'Clear search',
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Curated collections carousel
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (categories) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.lg,
                        AppSpacing.screenHorizontal,
                        AppSpacing.sm,
                      ),
                      child: ElaraSectionLabel(
                        'Collections',
                        trailing: _selectedCategoryId != null
                            ? TextButton(
                                onPressed: () {
                                  setState(() => _selectedCategoryId = null);
                                  _loadInitial();
                                },
                                child: const Text('All collections'),
                              )
                            : null,
                      ),
                    ),
                    SizedBox(
                      height: collectionCardHeight,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenHorizontal,
                        ),
                        itemCount: categories.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final selected = _selectedCategoryId == cat.id;
                          return SizedBox(
                            width: 184,
                            child: ElaraCard(
                              tier: ElaraSurfaceTier.low,
                              showShadow: false,
                              backgroundColor: selected
                                  ? colors.accentSoft
                                  : colors.surfaceLow,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _selectedCategoryId =
                                      selected ? null : cat.id;
                                });
                                _loadInitial();
                              },
                              borderRadius: AppSpacing.radiusMd,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cat.name,
                                    style:
                                        context.textTheme.titleSmall?.copyWith(
                                      color: selected
                                          ? colors.onAccentSoft
                                          : colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Flexible(
                                    child: Text(
                                      cat.description,
                                      style:
                                          context.textTheme.bodySmall?.copyWith(
                                        fontSize: 11.5,
                                        color: selected
                                            ? colors.onAccentSoft
                                                .withValues(alpha: 0.85)
                                            : colors.textSecondary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    pluralize(cat.wordCount, 'word'),
                                    style:
                                        context.textTheme.labelSmall?.copyWith(
                                      letterSpacing: 0.6,
                                      color: selected
                                          ? colors.onAccentSoft
                                          : colors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),

            // Difficulty filter pills
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All levels',
                        selected: _selectedDifficulty == null,
                        onTap: () {
                          if (_selectedDifficulty == null) return;
                          HapticFeedback.selectionClick();
                          setState(() => _selectedDifficulty = null);
                          _loadInitial();
                        },
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ...DifficultyLevel.values.map(
                        (level) => Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: _FilterPill(
                            label: level.label,
                            selected: _selectedDifficulty == level,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedDifficulty =
                                    _selectedDifficulty == level ? null : level;
                              });
                              _loadInitial();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // A–Z index bar
            SliverToBoxAdapter(
              child: SizedBox(
                height: AppSpacing.minTouchTarget,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                    vertical: 2,
                  ),
                  itemCount: _alphabet.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final letter = isAll ? null : _alphabet[index - 1];
                    final selected = _selectedLetter == letter;
                    return Material(
                      color:
                          selected ? colors.accentSoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          if (_selectedLetter == letter) return;
                          HapticFeedback.selectionClick();
                          setState(() => _selectedLetter = letter);
                          _loadInitial();
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 44,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            isAll ? 'A–Z' : letter!,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: selected
                                  ? colors.onAccentSoft
                                  : colors.outline,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Count + reset
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    if (_error == null)
                      Text(
                        _loading
                            ? 'Loading…'
                            : _hasMore
                                ? '${_words.length}+ words'
                                : pluralize(_words.length, 'word'),
                        style: context.textTheme.bodySmall,
                      ),
                    const Spacer(),
                    if (_hasActiveFilters)
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Reset filters'),
                      ),
                  ],
                ),
              ),
            ),

            // Word list
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: ElaraLoadingState(),
              )
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ElaraErrorState(
                  message: _error!,
                  onRetry: _loadInitial,
                ),
              )
            else if (_words.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ElaraEmptyState(
                  elaraIcon: ElaraIconId.searchOff,
                  title: 'No matching words',
                  subtitle:
                      'Try another keyword or clear your active filters.',
                  actionLabel: _hasActiveFilters ? 'Reset filters' : null,
                  onAction: _hasActiveFilters ? _clearFilters : null,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  MediaQuery.paddingOf(context).bottom + AppSpacing.md,
                ),
                sliver: SliverList.separated(
                  itemCount: _words.length +
                      (_loadingMore || _loadMoreError != null ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index >= _words.length) {
                      if (_loadMoreError != null) {
                        return Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: _loadMore,
                              child: const Text('Retry loading more'),
                            ),
                          ),
                        );
                      }
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: ElaraLoadingState(),
                      );
                    }
                    final word = _words[index];
                    return WordSummaryTile(
                      key: ValueKey(word.id),
                      word: word,
                      onTap: () => context.push(AppRoutes.wordDetail(word.id)),
                      onBookmarkTap: () => _toggleBookmark(word),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final radius = BorderRadius.circular(context.elaraStyles.buttonRadius);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.surfaceLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Center(
                child: Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    color:
                        selected ? colors.onAccentSoft : colors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
