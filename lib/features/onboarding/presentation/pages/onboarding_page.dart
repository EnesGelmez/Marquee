import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/marquee_button.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage      = 0;

  List<_OnboardingData> _getPages(AppLocalizations l) => [
    _OnboardingData(
      emoji:    '🎬',
      title:    l.onboardingTitle1,
      body:     l.onboardingBody1,
      gradient: const [Color(0xFF7B6CF6), Color(0xFFB8A8FF)],
    ),
    _OnboardingData(
      emoji:    '🗂️',
      title:    l.onboardingTitle2,
      body:     l.onboardingBody2,
      gradient: const [Color(0xFF5C9C9A), Color(0xFF8FD1CE)],
    ),
    _OnboardingData(
      emoji:    '✨',
      title:    l.onboardingTitle3,
      body:     l.onboardingBody3,
      gradient: const [Color(0xFFC49A6A), Color(0xFFE8C49A)],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    HapticFeedback.mediumImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingDone, true);
    if (mounted) context.go(AppRoutes.home);
  }

  void _next(int pageCount) {
    if (_currentPage < pageCount - 1) {
      HapticFeedback.selectionClick();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve:    Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages  = _getPages(context.l);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg, top: AppSpacing.sm),
                child: TextButton(
                  onPressed: _complete,
                  child: Text(
                    context.l.skip,
                    style: AppTypography.labelMedium(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: pages.length,
                itemBuilder: (ctx, i) => _OnboardingPageView(
                  data:    pages[i],
                  isDark:  isDark,
                  isActive: i == _currentPage,
                ),
              ),
            ),

            // Dots
            _Dots(current: _currentPage, count: pages.length, isDark: isDark),
            const SizedBox(height: AppSpacing.x2l),

            // CTA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3l),
              child: SizedBox(
                width: double.infinity,
                child: MarqueeButton(
                  label: _currentPage == pages.length - 1 ? context.l.getStarted : context.l.next,
                  onPressed: () => _next(pages.length),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x3l),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String emoji;
  final String title;
  final String body;
  final List<Color> gradient;

  const _OnboardingData({
    required this.emoji,
    required this.title,
    required this.body,
    required this.gradient,
  });
}

class _OnboardingPageView extends StatelessWidget {
  final _OnboardingData data;
  final bool isDark;
  final bool isActive;

  const _OnboardingPageView({
    required this.data,
    required this.isDark,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3l),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Hero emoji in gradient circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape:    BoxShape.circle,
              gradient: LinearGradient(
                begin:  Alignment.topLeft,
                end:    Alignment.bottomRight,
                colors: data.gradient,
              ),
              boxShadow: [
                BoxShadow(
                  color:       data.gradient.first.withValues(alpha: isDark ? 0.4 : 0.3),
                  blurRadius:  40,
                  offset:      const Offset(0, 16),
                ),
              ],
            ),
            child: Center(
              child: Text(data.emoji, style: const TextStyle(fontSize: 56)),
            ),
          )
              .animate(target: isActive ? 1 : 0)
              .scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1),
                  duration: 500.ms, curve: Curves.elasticOut),

          const SizedBox(height: AppSpacing.x4l),

          // Title
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: AppTypography.displayMedium(
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          )
              .animate(target: isActive ? 1 : 0)
              .fadeIn(duration: 400.ms, delay: 100.ms)
              .slideY(begin: 0.15, end: 0, duration: 400.ms,
                  delay: 100.ms, curve: Curves.easeOutCubic),

          const SizedBox(height: AppSpacing.lg),

          // Body
          Text(
            data.body,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          )
              .animate(target: isActive ? 1 : 0)
              .fadeIn(duration: 400.ms, delay: 200.ms)
              .slideY(begin: 0.15, end: 0, duration: 400.ms,
                  delay: 200.ms, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int current;
  final int count;
  final bool isDark;

  const _Dots({required this.current, required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.accentDark : AppColors.accentLight;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve:    Curves.easeOutCubic,
          margin:   const EdgeInsets.symmetric(horizontal: 4),
          width:    isActive ? 24 : 8,
          height:   8,
          decoration: BoxDecoration(
            color:        isActive ? accent : accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        );
      }),
    );
  }
}
