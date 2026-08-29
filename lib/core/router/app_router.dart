import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/media_item.dart';
import '../../features/collection/presentation/pages/collection_detail_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/movie_detail/presentation/pages/movie_detail_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../utils/constants.dart';

abstract final class AppRoutes {
  static const onboarding      = '/onboarding';
  static const home            = '/';
  static const collectionDetail= '/collection/:id';
  static const mediaDetail     = '/media/:id';
  static const search          = '/search';
  static const settings        = '/settings';
}

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: AppRoutes.home,
      redirect: _redirectLogic,
      routes: [
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (ctx, state) => _fade(state, const OnboardingPage()),
        ),
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (ctx, state) => _fade(state, const HomePage()),
        ),
        GoRoute(
          path: AppRoutes.collectionDetail,
          pageBuilder: (ctx, state) {
            final id = state.pathParameters['id']!;
            return _slide(state, CollectionDetailPage(collectionId: id));
          },
        ),
        GoRoute(
          path: AppRoutes.mediaDetail,
          pageBuilder: (ctx, state) {
            final item = state.extra as MediaItem;
            return _hero(state, MovieDetailPage(mediaItem: item));
          },
        ),
        GoRoute(
          path: AppRoutes.search,
          pageBuilder: (ctx, state) {
            final extra      = state.extra as Map<String, dynamic>?;
            final collectionId = extra?['collectionId'] as String?;
            return _slide(state, SearchPage(collectionId: collectionId));
          },
        ),
        GoRoute(
          path: AppRoutes.settings,
          pageBuilder: (ctx, state) => _slide(state, const SettingsPage()),
        ),
      ],
    );
  }

  static Future<String?> _redirectLogic(
      BuildContext context, GoRouterState state) async {
    final prefs = await SharedPreferences.getInstance();
    final done  = prefs.getBool(AppConstants.keyOnboardingDone) ?? false;
    if (!done && state.matchedLocation != AppRoutes.onboarding) {
      return AppRoutes.onboarding;
    }
    return null;
  }

  // ── Transition helpers ────────────────────────────────────────────────────

  static Page<void> _fade(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key:              state.pageKey,
        child:            child,
        transitionDuration: const Duration(milliseconds: 280),
        transitionsBuilder: (ctx, anim, _, c) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: c,
        ),
      );

  static Page<void> _slide(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key:              state.pageKey,
        child:            child,
        transitionDuration: const Duration(milliseconds: 320),
        transitionsBuilder: (ctx, anim, _, c) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end:   Offset.zero,
            ).animate(curved),
            child: FadeTransition(
              opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
              child: c,
            ),
          );
        },
      );

  static Page<void> _hero(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key:              state.pageKey,
        child:            child,
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (ctx, anim, _, c) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutQuart);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: c,
            ),
          );
        },
      );
}
