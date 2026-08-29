import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/collection_item.dart';
import '../../../../shared/widgets/media_poster.dart';

class MediaGridItem extends StatelessWidget {
  final CollectionItem              item;
  final VoidCallback                onTap;
  final VoidCallback?               onRemove;
  final void Function(double? score)? onRate;
  final int                         animIndex;

  const MediaGridItem({
    super.key,
    required this.item,
    required this.onTap,
    this.onRemove,
    this.onRate,
    this.animIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showOptions(context);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Poster
          AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(
              children: [
                MediaPoster(
                  posterPath:   item.mediaItem.posterPath,
                  heroTag:      'poster_${item.mediaItem.tmdbId}',
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                // Watched overlay
                if (item.isWatched)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color:        Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Center(
                        child: Icon(Icons.check_rounded,
                            color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                // Personal score badge
                if (item.personalScore != null)
                  Positioned(
                    top: 6, right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color:        Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        item.personalScore!.toRatingString(),
                        style: AppTypography.labelSmall(color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.mediaItem.title,
            style:    AppTypography.labelMedium(color: context.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (item.mediaItem.displayYear.isNotEmpty)
            Text(
              item.mediaItem.displayYear,
              style: AppTypography.labelSmall(color: context.textTertiary),
            ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 250.ms, delay: (animIndex * 40).ms)
        .scale(begin: const Offset(0.92, 0.92), duration: 250.ms,
            delay: (animIndex * 40).ms, curve: Curves.easeOutCubic);
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _GridItemOptions(
        item:     item,
        onRemove: onRemove,
        onRate:   onRate,
      ),
    );
  }
}

// ── Star rating sheet ─────────────────────────────────────────────────────────

void showRatingSheet(
  BuildContext context,
  CollectionItem item,
  void Function(double? score) onRate,
) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) => _RatingSheet(item: item, onRate: onRate),
  );
}

class _RatingSheet extends StatefulWidget {
  final CollectionItem              item;
  final void Function(double? score) onRate;
  const _RatingSheet({required this.item, required this.onRate});
  @override State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  late double? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.item.personalScore;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        context.surfaceColor,
        borderRadius: AppRadius.sheetRadius,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:        context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Text('My Rating',
                  style: AppTypography.headlineSmall(color: context.textPrimary)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = (i + 1).toDouble();
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selected = star);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        (_selected ?? 0) >= star
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size:  44,
                        color: const Color(0xFFD4A027),
                      ),
                    ),
                  );
                }),
              ),
            ),
            if (_selected != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onRate(null);
                },
                child: Text('Clear Rating',
                    style: AppTypography.labelMedium(color: context.textTertiary)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onRate(_selected);
                  },
                  child: Text(_selected != null
                      ? 'Save ${_selected!.toInt()}/5 ★'
                      : 'Select a rating'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridItemOptions extends StatelessWidget {
  final CollectionItem              item;
  final VoidCallback?               onRemove;
  final void Function(double? score)? onRate;

  const _GridItemOptions({required this.item, this.onRemove, this.onRate});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        context.surfaceColor,
        borderRadius: AppRadius.sheetRadius,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:        context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                item.mediaItem.title,
                style: AppTypography.titleLarge(color: context.textPrimary),
              ),
            ),
            const Divider(),
            if (onRate != null) ...[
              ListTile(
                leading: Icon(Icons.star_rounded,
                    color: const Color(0xFFD4A027)),
                title: Text('Rate',
                    style: AppTypography.bodyMedium(color: context.textPrimary)),
                trailing: item.personalScore != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) => Icon(
                          i < (item.personalScore ?? 0) ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 16,
                          color: const Color(0xFFD4A027),
                        )),
                      )
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  showRatingSheet(context, item, onRate!);
                },
              ),
            ],
            if (onRemove != null)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline,
                    color: Color(0xFFE47070)),
                title: Text('Remove from collection',
                    style: AppTypography.bodyMedium(
                        color: const Color(0xFFE47070))),
                onTap: () {
                  Navigator.pop(context);
                  onRemove!();
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
