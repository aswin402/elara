import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/elara_icons.dart';
import '../../core/widgets/elara_widgets.dart';
import '../models/vocabulary_models.dart';

/// Shared word summary card used across Explore and Bookmarks without
/// cross-feature presentation coupling.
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
    final styles = context.elaraStyles;

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        word.word,
                        style: TextStyle(
                          fontFamily: AppTypography.displayFamilyFor(
                            styles.typographyStyle,
                          ),
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (word.status.isLearned) ...[
                      const SizedBox(width: AppSpacing.xs),
                      ElaraIcon(
                        ElaraIconId.checkCircle,
                        size: 16,
                        color: colors.success,
                        semanticLabel: word.status.label,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${word.phonetic} · ${word.partOfSpeech} · ${word.categoryName}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  word.definition,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onBookmarkTap,
            tooltip: word.isBookmarked ? 'Remove bookmark' : 'Bookmark word',
            icon: ElaraIcon(
              ElaraIconId.bookmark,
              active: word.isBookmarked,
              size: 21,
              color: word.isBookmarked ? colors.accent : colors.outline,
            ),
          ),
        ],
      ),
    );
  }
}
