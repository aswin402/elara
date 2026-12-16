import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_reading_view.dart';

/// Distraction-free reading pass through the user's saved bookmarks.
class BookmarkReviewScreen extends ConsumerStatefulWidget {
  const BookmarkReviewScreen({super.key});

  @override
  ConsumerState<BookmarkReviewScreen> createState() =>
      _BookmarkReviewScreenState();
}

class _BookmarkReviewScreenState extends ConsumerState<BookmarkReviewScreen> {
  final PageController _controller = PageController();
  List<WordDetailModel>? _words;
  String? _error;
  int _index = 0;
  bool _animating = false;
  int _loadGen = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final gen = ++_loadGen;
    setState(() {
      _error = null;
      _words = null;
      _index = 0;
    });
    try {
      final list =
          await ref.read(bookmarkRepositoryProvider).getBookmarkedWordDetails();
      if (!mounted || gen != _loadGen) return;
      setState(() => _words = list);
    } catch (e) {
      if (!mounted || gen != _loadGen) return;
      setState(() => _error = e.toString());
    }
  }

  Future<void> _stepPage(int delta, int total) async {
    if (_animating || !_controller.hasClients) return;
    final next = _index + delta;
    if (next < 0) return;
    if (next >= total) {
      context.pop();
      return;
    }

    HapticFeedback.selectionClick();
    _animating = true;
    try {
      await _controller.animateToPage(
        next,
        duration: AppSpacing.motion(context, AppSpacing.motionNormal),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _animating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved review')),
        body: ElaraErrorState(message: _error!, onRetry: _load),
      );
    }

    final words = _words;
    if (words == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved review')),
        body: const ElaraLoadingState(),
      );
    }
    if (words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved review')),
        body: ElaraEmptyState(
          icon: Icons.bookmark_border_rounded,
          title: 'Nothing to review',
          subtitle: 'Bookmark words you want to revisit calmly.',
          actionLabel: 'Go back',
          onAction: () => context.pop(),
        ),
      );
    }

    final safeIndex = _index.clamp(0, words.length - 1);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close review',
                  ),
                  Expanded(
                    child: Text(
                      'Saved ${safeIndex + 1} of ${words.length}',
                      style: context.textTheme.labelMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTouchTarget),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: words.length,
                onPageChanged: (i) {
                  if (mounted) setState(() => _index = i);
                },
                itemBuilder: (context, index) => WordReadingView(
                  key: ValueKey(words[index].id),
                  word: words[index],
                  showStudyInsights: true,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ElaraGlassBottomBar(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: safeIndex > 0
                    ? () => _stepPage(-1, words.length)
                    : null,
                child: const Text('Previous'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ElaraPrimaryButton(
                label: safeIndex < words.length - 1 ? 'Next' : 'Done',
                onPressed: () => _stepPage(1, words.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
