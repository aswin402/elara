import 'dart:ui';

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
    try {
      final list =
          await ref.read(bookmarkRepositoryProvider).getBookmarkedWordDetails();
      if (mounted) setState(() => _words = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ElaraErrorState(message: _error!, onRetry: _load),
      );
    }

    final words = _words;
    if (words == null) {
      return const Scaffold(body: ElaraLoadingState());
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
                      'Saved ${_index + 1} of ${words.length}',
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
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, index) => WordReadingView(
                  word: words[index],
                  showStudyInsights: true,
                ),
              ),
            ),
          ],
        ),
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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _index > 0
                            ? () {
                                HapticFeedback.selectionClick();
                                _controller.previousPage(
                                  duration: AppSpacing.motion(
                                    context,
                                    AppSpacing.motionNormal,
                                  ),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            : null,
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElaraPrimaryButton(
                        label: _index < words.length - 1 ? 'Next' : 'Done',
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          if (_index < words.length - 1) {
                            _controller.nextPage(
                              duration: AppSpacing.motion(
                                context,
                                AppSpacing.motionNormal,
                              ),
                              curve: Curves.easeOutCubic,
                            );
                          } else {
                            context.pop();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
