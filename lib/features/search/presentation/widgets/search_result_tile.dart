import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/media_item.dart';
import '../../../../shared/widgets/media_poster.dart';

class SearchResultTile extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;
  final VoidCallback? onAdd;
  final bool added;

  const SearchResultTile({
    super.key,
    required this.item,
    required this.onTap,
    this.onAdd,
    this.added = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
          vertical:   AppSpacing.sm,
        ),
        child: Row(
          children: [
            // Poster
            Hero(
              tag: 'poster_${item.tmdbId}',
              child: MediaPoster(
                posterPath:   item.posterPath,
                width:        52,
                height:       78,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),

            const SizedBox(width: AppSpacing.lg),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style:    AppTypography.titleMedium(color: context.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _Chip(label: item.isMovie ? 'Movie' : 'TV Show'),
                      if (item.displayYear.isNotEmpty) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          item.displayYear,
                          style: AppTypography.labelSmall(color: context.textTertiary),
                        ),
                      ],
                    ],
                  ),
                  if (item.voteAverage > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(Icons.star_rounded,
                            size: 13, color: const Color(0xFFD4A027)),
                        const SizedBox(width: 3),
                        Text(
                          item.voteAverage.toRatingString(),
                          style: AppTypography.labelSmall(color: context.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            if (added)
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color:        const Color(0xFF6AB187),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
              )
            else if (onAdd != null)
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onAdd!();
                },
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color:        context.accentColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded,
                  color: context.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color:        context.surfaceVarColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall(color: context.textSecondary),
      ),
    );
  }
}
