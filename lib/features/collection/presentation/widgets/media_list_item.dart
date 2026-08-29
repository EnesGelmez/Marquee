import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/collection_item.dart';
import '../../../../shared/widgets/media_poster.dart';
import 'media_grid_item.dart' show showRatingSheet;

class MediaListItem extends StatelessWidget {
  final CollectionItem              item;
  final VoidCallback                onTap;
  final VoidCallback?               onRemove;
  final void Function(double? score)? onRate;

  const MediaListItem({
    super.key,
    required this.item,
    required this.onTap,
    this.onRemove,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final media = item.mediaItem;

    return Dismissible(
      key:        ValueKey(item.id),
      direction:  DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding:   const EdgeInsets.only(right: AppSpacing.x2l),
        color:     const Color(0xFFE47070),
        child:     const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        return true;
      },
      onDismissed: (_) => onRemove?.call(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap:    () { HapticFeedback.selectionClick(); onTap(); },
        onLongPress: onRate != null
            ? () {
                HapticFeedback.mediumImpact();
                showRatingSheet(context, item, onRate!);
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
            vertical:   AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Poster
              MediaPoster(
                posterPath:   media.posterPath,
                heroTag:      'poster_${media.tmdbId}',
                width:        52,
                height:       78,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),

              const SizedBox(width: AppSpacing.lg),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(media.title,
                        style:    AppTypography.titleMedium(color: context.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        if (media.displayYear.isNotEmpty)
                          Text(media.displayYear,
                              style: AppTypography.labelSmall(
                                  color: context.textTertiary)),
                        if (media.displayYear.isNotEmpty && media.genres.isNotEmpty)
                          Text(' · ',
                              style: AppTypography.labelSmall(
                                  color: context.textTertiary)),
                        if (media.genres.isNotEmpty)
                          Expanded(
                            child: Text(
                              media.genres.take(2).join(', '),
                              style:    AppTypography.labelSmall(
                                  color: context.textTertiary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                    if (media.voteAverage > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star_rounded,
                              size: 12, color: const Color(0xFFD4A027)),
                          const SizedBox(width: 3),
                          Text(media.voteAverage.toRatingString(),
                              style: AppTypography.labelSmall(
                                  color: context.textSecondary)),
                          if (item.isWatched) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Icon(Icons.check_circle_outline_rounded,
                                size: 13, color: const Color(0xFF6AB187)),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              if (item.personalScore != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) => Icon(
                        i < (item.personalScore ?? 0) ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 12,
                        color: const Color(0xFFD4A027),
                      )),
                    ),
                  ],
                )
              else
                Icon(Icons.chevron_right_rounded,
                    color: context.textTertiary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
