import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/elara_icons.dart';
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
  bool _togglingBookmark = false;

  Future<void> _toggleBookmark() async {
    if (_togglingBookmark) return;
    _togglingBookmark = true;
    HapticFeedback.selectionClick();
    try {
      final saved = await ref
          .read(bookmarkRepositoryProvider)
          .toggleBookmark(widget.wordId);
      if (!mounted) return;
      bumpDataRefresh(ref);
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
    } finally {
      _togglingBookmark = false;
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
      if (!mounted) return;
      bumpDataRefresh(ref);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Marked as learned.'),
            duration: Duration(seconds: 2),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save progress. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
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
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const ElaraLoadingState(),
      ),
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

        final isLearned = word.progress?.status.isLearned ?? false;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                onPressed: _toggleBookmark,
                icon: ElaraIcon(
                  ElaraIconId.bookmark,
                  active: word.isBookmarked,
                  size: 22,
                  color:
                      word.isBookmarked ? colors.accent : colors.textSecondary,
                ),
                tooltip:
                    word.isBookmarked ? 'Remove bookmark' : 'Bookmark word',
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: WordReadingView(
            key: ValueKey(word.id),
            word: word,
            showStudyInsights: true,
          ),
          bottomNavigationBar: ElaraGlassBottomBar(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
            child: SizedBox(
              width: double.infinity,
              child: isLearned
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: ElaraIcon(
                        ElaraIconId.checkCircle,
                        size: 18,
                        color: colors.success.withValues(alpha: 0.75),
                      ),
                      label: Text(
                        word.progress!.status == LearningStatus.mastered
                            ? 'Mastered'
                            : 'In your learned vocabulary',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    )
                  : ElaraPrimaryButton(
                      elaraIcon: ElaraIconId.check,
                      label: 'Mark as learned',
                      onPressed: _busy ? null : _markLearned,
                    ),
            ),
          ),
        );
      },
    );
  }
}
