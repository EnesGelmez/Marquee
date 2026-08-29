import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/collection.dart';

class CollectionCard extends StatelessWidget {
  final Collection    collection;
  final VoidCallback  onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final int           animIndex;

  const CollectionCard({
    super.key,
    required this.collection,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.animIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark  = context.isDark;
    final color   = collection.color;
    final posters = collection.previewPosters;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showContextMenu(context);
      },
      child: Container(
        decoration: BoxDecoration(
          color:        isDark ? context.surfaceColor : Colors.white,
          borderRadius: AppRadius.cardRadius,
          boxShadow: [
            BoxShadow(
              color:      color.withValues(alpha: isDark ? 0.22 : 0.14),
              blurRadius: 18,
              offset:     const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Full-card color wash gradient
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end:   Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: isDark ? 0.14 : 0.08),
                      color.withValues(alpha: isDark ? 0.04 : 0.02),
                    ],
                  ),
                ),
              ),
            ),

            // Left accent strip
            Positioned(
              left: 0, top: 0, bottom: 0,
              child: Container(width: 4, color: color),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x2l, AppSpacing.lg,
                AppSpacing.lg,  AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top row: icon badge + name + count ──────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Emoji badge
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color:        color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Center(
                          child: Text(
                            collection.icon,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),

                      // Name + description
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              collection.name,
                              style: AppTypography.titleLarge(color: context.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (collection.description != null &&
                                collection.description!.isNotEmpty)
                              Text(
                                collection.description!,
                                style: AppTypography.labelMedium(color: context.textTertiary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),

                      // Count pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical:   3,
                        ),
                        decoration: BoxDecoration(
                          color:        color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          '${collection.itemCount}',
                          style: AppTypography.labelSmall(color: color),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Poster strip ─────────────────────────────────────────
                  SizedBox(
                    height: 80,
                    child: posters.isEmpty
                        ? _EmptyPosterStrip(color: color, context: context)
                        : _PosterStrip(
                            posters:    posters,
                            itemCount:  collection.itemCount,
                            accentColor: color,
                          ),
                  ),
                ],
              ),
            ),

            // Chevron
            Positioned(
              right: AppSpacing.lg,
              top:   0, bottom: 0,
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: context.textTertiary,
                  size:  20,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 350.ms, delay: (animIndex * 60).ms)
        .slideY(begin: 0.06, end: 0, duration: 350.ms,
            delay: (animIndex * 60).ms, curve: Curves.easeOutCubic);
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _CollectionContextMenu(
        collection: collection,
        onEdit:     onEdit,
        onDelete:   onDelete,
      ),
    );
  }
}

// ── Poster strip ───────────────────────────────────────────────────────────────

class _PosterStrip extends StatelessWidget {
  final List<String> posters;
  final int          itemCount;
  final Color        accentColor;

  const _PosterStrip({
    required this.posters,
    required this.itemCount,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = context.isDark;
    final visible   = posters.take(3).toList();
    final remaining = itemCount - visible.length;

    return Row(
      children: [
        for (final path in visible) ...[
          _PosterThumb(path: path, isDark: isDark),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (remaining > 0)
          _MoreBadge(count: remaining, color: accentColor),
      ],
    );
  }
}

class _PosterThumb extends StatelessWidget {
  final String path;
  final bool   isDark;
  const _PosterThumb({required this.path, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: CachedNetworkImage(
        imageUrl:    AppConfig.posterUrl(path),
        width:       54,
        height:      80,
        fit:         BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 54, height: 80,
          color: isDark
              ? const Color(0xFF25252F)
              : const Color(0xFFF0EBE2),
        ),
        errorWidget: (_, __, ___) => Container(
          width: 54, height: 80,
          color: isDark
              ? const Color(0xFF25252F)
              : const Color(0xFFF0EBE2),
        ),
      ),
    );
  }
}

class _MoreBadge extends StatelessWidget {
  final int   count;
  final Color color;
  const _MoreBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54, height: 80,
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Center(
        child: Text(
          '+$count',
          style: AppTypography.labelMedium(color: color),
        ),
      ),
    );
  }
}

class _EmptyPosterStrip extends StatelessWidget {
  final Color        color;
  final BuildContext context;
  const _EmptyPosterStrip({required this.color, required this.context});

  @override
  Widget build(BuildContext ctx) {
    return Row(
      children: [
        for (int i = 0; i < 4; i++) ...[
          Container(
            width: 54, height: 80,
            decoration: BoxDecoration(
              color:        color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: color.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
          ),
          if (i < 3) const SizedBox(width: AppSpacing.sm),
        ],
        const SizedBox(width: AppSpacing.lg),
        Text(
          'Add films\nto get started',
          style: AppTypography.labelSmall(color: ctx.textTertiary),
        ),
      ],
    );
  }
}

// ── Context menu ───────────────────────────────────────────────────────────────

class _CollectionContextMenu extends StatelessWidget {
  final Collection  collection;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CollectionContextMenu({
    required this.collection,
    this.onEdit,
    this.onDelete,
  });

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
                margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color:        context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical:   AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(collection.icon, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      collection.name,
                      style: AppTypography.titleLarge(color: context.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            if (onEdit != null)
              ListTile(
                leading: Icon(Icons.edit_outlined, color: context.textPrimary),
                title:   Text('Edit',
                    style: AppTypography.bodyMedium(color: context.textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  onEdit!();
                },
              ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: Color(0xFFE47070)),
                title: Text('Delete',
                    style: AppTypography.bodyMedium(
                        color: const Color(0xFFE47070))),
                onTap: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
