import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../explore/presentation/explore_screen.dart';

/// Offline saved bookmarks library styled with Organic Minimalist tonal search.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _removeBookmark(String wordId) async {
    HapticFeedback.selectionClick();
    await ref.read(bookmarkRepositoryProvider).toggleBookmark(wordId);
    bumpDataRefresh(ref);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final bookmarksAsync = ref.watch(bookmarkedWordsProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        actions: [
          bookmarksAsync.maybeWhen(
            data: (words) => words.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton.icon(
                      onPressed: () => context.push('/bookmarks/review'),
                      icon: const Icon(Icons.auto_stories_outlined, size: 18),
                      label: const Text('Review'),
                    ),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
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
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search saved words…',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(Icons.search_rounded, color: colors.primary),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 20),
                        tooltip: 'Clear search',
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: bookmarksAsync.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const ElaraLoadingState(),
              error: (err, _) => ElaraErrorState(
                message: err.toString(),
                onRetry: () => bumpDataRefresh(ref),
              ),
              data: (words) {
                if (words.isEmpty) {
                  return ElaraEmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: _query.isEmpty
                        ? 'No bookmarked words yet'
                        : 'No matching bookmarks',
                    subtitle: _query.isEmpty
                        ? 'Tap the bookmark icon on any word you want to revisit later.'
                        : 'Try searching with a different keyword.',
                    actionLabel: _query.isEmpty ? 'Explore words' : null,
                    onAction:
                        _query.isEmpty ? () => context.go('/explore') : null,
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
                      onTap: () => context.push('/word/${word.id}'),
                      onBookmarkTap: () => _removeBookmark(word.id),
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
