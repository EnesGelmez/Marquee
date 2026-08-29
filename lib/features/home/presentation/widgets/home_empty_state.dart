import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';

class HomeEmptyState extends StatelessWidget {
  final VoidCallback onCreateTapped;

  const HomeEmptyState({super.key, required this.onCreateTapped});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Cinematic film reel illustration (emoji-based)
            Text('🎞️', style: const TextStyle(fontSize: 64))
                .animate()
                .scale(begin: const Offset(0.6, 0.6), duration: 600.ms, curve: Curves.elasticOut),

            const SizedBox(height: AppSpacing.x3l),

            Text(
              context.l.homeEmptyTitle,
              style: AppTypography.displaySmall(color: context.textPrimary),
              textAlign: TextAlign.center,
            )
                .animate(delay: 100.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),

            const SizedBox(height: AppSpacing.md),

            Text(
              context.l.homeEmptyBody,
              style: AppTypography.bodyLarge(color: context.textSecondary),
              textAlign: TextAlign.center,
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),

            const SizedBox(height: AppSpacing.x4l),

            TextButton.icon(
              onPressed:  onCreateTapped,
              icon:  const Icon(Icons.add_rounded),
              label: Text(context.l.newCollection),
            )
                .animate(delay: 350.ms)
                .fadeIn(duration: 300.ms),
          ],
        ),
      ),
    );
  }
}
