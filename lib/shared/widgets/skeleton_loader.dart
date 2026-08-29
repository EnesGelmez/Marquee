import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_radius.dart';
import '../../core/utils/extensions.dart';

// Configurable shimmer skeleton block.
class SkeletonBlock extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Shimmer.fromColors(
      baseColor:      isDark ? const Color(0xFF1E1E2A) : const Color(0xFFECE8E0),
      highlightColor: isDark ? const Color(0xFF2A2A38) : const Color(0xFFF8F5EF),
      child: Container(
        width:          width,
        height:         height,
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

// A skeleton card that mimics a collection card.
class SkeletonCollectionCard extends StatelessWidget {
  const SkeletonCollectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Shimmer.fromColors(
      baseColor:      isDark ? const Color(0xFF1A1A22) : const Color(0xFFECE8E0),
      highlightColor: isDark ? const Color(0xFF242430) : const Color(0xFFF8F5EF),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: AppRadius.cardRadius,
        ),
      ),
    );
  }
}

// A skeleton row for search/list results.
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Shimmer.fromColors(
      baseColor:      isDark ? const Color(0xFF1A1A22) : const Color(0xFFECE8E0),
      highlightColor: isDark ? const Color(0xFF242430) : const Color(0xFFF8F5EF),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 52, height: 78,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14, width: double.infinity, color: Colors.white,
                    margin: const EdgeInsets.only(right: 80),
                  ),
                  const SizedBox(height: 8),
                  Container(height: 11, width: 120, color: Colors.white),
                  const SizedBox(height: 6),
                  Container(height: 11, width: 80, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
