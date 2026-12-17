import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_icons.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_summary_tile.dart';

/// Offline saved bookmarks library styled with Organic Minimalist tonal search.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';
  bool _toggling = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      final next = value.trim();
      if (next != _query) {
        setState(() => _query = next);
      }
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _removeBookmark(WordSummaryModel word) async {
    if (_toggling) return;
    _toggling = true;
    HapticFeedback.selectionClick();
    try {
      await ref.read(bookmarkRepositoryProvider).toggleBookmark(word.id);
      if (!mounted) return;
      bumpDataRefresh(ref);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Removed "${word.word}" from bookmarks'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                await ref
                    .read(bookmarkRepositoryProvider)
                    .toggleBookmark(word.id);
                if (!mounted) return;
                bumpDataRefresh(ref);
              },
            ),
          ),
        );
    } finally {
      _toggling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final allBookmarksAsync = ref.watch(bookmarkedWordsProvider(''));
    final filteredAsync = _query.isEmpty
        ? allBookmarksAsync
        : ref.watch(bookmarkedWordsProvider(_query));

    final hasAnyBookmarks =
        allBookmarksAsync.valueOrNull?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        actions: [
          if (hasAnyBookmarks)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () => context.push(AppRoutes.bookmarksReview),
                icon: ElaraIcon(
                  ElaraIconId.book,
                  size: 18,
                  color: colors.accent,
                ),
                label: const Text('Review'),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.xs,
              AppSpacing.screenHorizontal,
              AppSpacing.md,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search saved words…',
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
                        onPressed: _clearSearch,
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
          Expanded(
            child: filteredAsync.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const ElaraLoadingState(),
              error: (err, _) => ElaraErrorState(
                message: err.toString(),
                onRetry: () => bumpDataRefresh(ref),
              ),
              data: (words) {
                if (words.isEmpty) {
                  return _query.isEmpty
                      ? ElaraEmptyState(
                          elaraIcon: ElaraIconId.bookmarks,
                          title: 'No bookmarked words yet',
                          subtitle:
                              'Tap the bookmark icon on any word you want to revisit later.',
                          actionLabel: 'Explore words',
                          onAction: () => context.go(AppRoutes.explore),
                        )
                      : ElaraEmptyState(
                          elaraIcon: ElaraIconId.searchOff,
                          title: 'No matching bookmarks',
                          subtitle: 'Try searching with a different keyword.',
                          actionLabel: 'Clear search',
                          onAction: _clearSearch,
                        );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl,
                  ),
                  itemCount: words.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final word = words[index];
                    return WordSummaryTile(
                      key: ValueKey(word.id),
                      word: word,
                      onTap: () => context.push(AppRoutes.wordDetail(word.id)),
                      onBookmarkTap: () => _removeBookmark(word),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
