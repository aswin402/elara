import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';

/// Organic Minimalist offline word explorer with borderless tonal search,
/// curated collections, difficulty pills, A–Z index, and paginated SQLite list.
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _loadingMore || _loading) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      _loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      setState(() => _query = value.trim());
      _loadInitial();
    });
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
      _hasMore = true;
    });
    try {
      final page = await ref.read(vocabularyRepositoryProvider).searchWords(
            query: _query,
            categoryId: _selectedCategoryId,
            difficulty: _selectedDifficulty,
            startsWithLetter: _selectedLetter,
            limit: _pageSize,
            offset: 0,
          );
      if (!mounted) return;
      setState(() {
        _words
          ..clear()
          ..addAll(page);
        _hasMore = page.length == _pageSize;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final page = await ref.read(vocabularyRepositoryProvider).searchWords(
            query: _query,
            categoryId: _selectedCategoryId,
            difficulty: _selectedDifficulty,
            startsWithLetter: _selectedLetter,
            limit: _pageSize,
            offset: _words.length,
          );
      if (!mounted) return;
      setState(() {
        _words.addAll(page);
        _hasMore = page.length == _pageSize;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _toggleBookmark(WordSummaryModel word) async {
    HapticFeedback.selectionClick();
    final saved =
        await ref.read(bookmarkRepositoryProvider).toggleBookmark(word.id);
    bumpDataRefresh(ref);
    if (!mounted) return;
    setState(() {
      final idx = _words.indexWhere((w) => w.id == word.id);
      if (idx != -1) {
        _words[idx] = _words[idx].copyWith(isBookmarked: saved);
      }
    });
  }

  void _clearFilters() {
    HapticFeedback.selectionClick();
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

    ref.listen<int>(dataRefreshTickProvider, (_, __) => _loadInitial());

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
                        onPressed: () => context.push('/bookmarks'),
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
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        Icons.search_rounded,
                        color: colors.primary,
                      ),
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                              _loadInitial();
                            },
                            icon: const Icon(Icons.close_rounded, size: 20),
                            tooltip: 'Clear search',
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Curated collections carousel (borderless tonal stacking)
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
                            ? GestureDetector(
                                onTap: () {
                                  setState(() => _selectedCategoryId = null);
                                  _loadInitial();
                                },
                                child: Text(
                                  'All collections',
                                  style: context.textTheme.labelMedium?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                    SizedBox(
                      height: 100,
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
                            width: 176,
                            child: ElaraCard(
                              tier: selected
                                  ? ElaraSurfaceTier.low
                                  : ElaraSurfaceTier.low,
                              backgroundColor:
                                  selected ? colors.accentSoft : colors.surfaceLow,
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
                                  Text(
                                    cat.description,
                                    style: context.textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                      color: selected
                                          ? colors.onAccentSoft
                                              .withValues(alpha: 0.85)
                                          : colors.textSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${cat.wordCount} words',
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
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                    vertical: 4,
                  ),
                  itemCount: _alphabet.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final letter = isAll ? null : _alphabet[index - 1];
                    final selected = _selectedLetter == letter;
                    return InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedLetter = letter);
                        _loadInitial();
                      },
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      child: Container(
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minWidth: 34),
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.accentSoft
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                        ),
                        child: Text(
                          isAll ? 'A–Z' : letter!,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: selected
                                ? colors.onAccentSoft
                                : colors.outline,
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
                    Text(
                      _loading
                          ? 'Loading…'
                          : '${_words.length}${_hasMore ? '+' : ''} ${_words.length == 1 ? 'word' : 'words'}',
                      style: context.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    if (_hasActiveFilters)
                      TextButton(
                        onPressed: _clearFilters,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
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
                  icon: Icons.search_off_rounded,
                  title: 'No matching words',
                  subtitle:
                      'Try another keyword or clear your active filters.',
                  actionLabel: _hasActiveFilters ? 'Reset filters' : null,
                  onAction: _hasActiveFilters ? _clearFilters : null,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.floatingNavBottomClearance,
                ),
                sliver: SliverList.separated(
                  itemCount: _words.length + (_loadingMore ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index >= _words.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: ElaraLoadingState(),
                      );
                    }
                    final word = _words[index];
                    return WordSummaryTile(
                      key: ValueKey(word.id),
                      word: word,
                      onTap: () => context.push('/word/${word.id}'),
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

/// Borderless elevated word summary tile with bold serif word and soft spacing.
class WordSummaryTile extends StatelessWidget {
  const WordSummaryTile({
    super.key,
    required this.word,
    required this.onTap,
    required this.onBookmarkTap,
  });

  final WordSummaryModel word;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      onTap: onTap,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word.word,
                        style: TextStyle(
                          fontFamily: AppTypography.serifFamily,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (word.status == LearningStatus.learned ||
                        word.status == LearningStatus.mastered) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: colors.success,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${word.partOfSpeech.toUpperCase()}  ·  ${word.categoryName}',
                  style: context.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 1.2,
                    color: colors.outline,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  word.definition,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onBookmarkTap,
            icon: Icon(
              word.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: word.isBookmarked ? colors.accent : colors.outline,
              size: 21,
            ),
            tooltip: word.isBookmarked ? 'Remove bookmark' : 'Bookmark word',
          ),
        ],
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: AnimatedContainer(
        duration: AppSpacing.motion(context, AppSpacing.motionFast),
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surfaceLow,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: selected ? colors.onAccentSoft : colors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
