import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_reading_view.dart';

/// Gallery-style full Word Detail exhibit with glassmorphic bottom action.
class WordDetailScreen extends ConsumerStatefulWidget {
  const WordDetailScreen({super.key, required this.wordId});

  final String wordId;

  @override
  ConsumerState<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends ConsumerState<WordDetailScreen> {
  bool _busy = false;

  Future<void> _toggleBookmark() async {
    HapticFeedback.selectionClick();
    final saved = await ref
        .read(bookmarkRepositoryProvider)
        .toggleBookmark(widget.wordId);
    bumpDataRefresh(ref);
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved ? 'Saved to bookmarks' : 'Removed from bookmarks',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _markLearned() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      HapticFeedback.mediumImpact();
      final dailyGoal = ref.read(userPreferencesProvider).dailyWordGoal;
      await ref.read(dailyLearningRepositoryProvider).markWordLearned(
            wordId: widget.wordId,
            dailyGoal: dailyGoal,
          );
      bumpDataRefresh(ref);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Marked as learned and scheduled for revision.'),
              duration: Duration(seconds: 2),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final detailAsync = ref.watch(wordDetailProvider(widget.wordId));

    return detailAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const Scaffold(body: ElaraLoadingState()),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: ElaraErrorState(
          message: err.toString(),
          onRetry: () => bumpDataRefresh(ref),
        ),
      ),
      data: (word) {
        if (word == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ElaraEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Word not found',
              subtitle:
                  'This entry is no longer available in your local catalog.',
            ),
          );
        }

        final isLearned = word.progress != null &&
            (word.progress!.status == LearningStatus.learned ||
                word.progress!.status == LearningStatus.mastered);

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                onPressed: _toggleBookmark,
                icon: Icon(
                  word.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: word.isBookmarked ? colors.accent : colors.textSecondary,
                ),
                tooltip:
                    word.isBookmarked ? 'Remove bookmark' : 'Bookmark word',
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: WordReadingView(
            word: word,
            showStudyInsights: true,
          ),
          bottomNavigationBar: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusXl),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: 0.88),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 28,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                    child: isLearned
                        ? OutlinedButton.icon(
                            onPressed: null,
                            icon: Icon(
                              Icons.check_circle_outline_rounded,
                              color: colors.success,
                            ),
                            label: Text(
                              word.progress!.status == LearningStatus.mastered
                                  ? 'Mastered'
                                  : 'In your learned vocabulary',
                              style: TextStyle(color: colors.textSecondary),
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElaraPrimaryButton(
                              icon: Icons.done_rounded,
                              label: 'Mark as learned',
                              onPressed: _busy ? null : _markLearned,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
