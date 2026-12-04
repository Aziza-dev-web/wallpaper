import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auto_wallpaper/presentation/auto_wallpaper_screen.dart';
import '../../features/categories/presentation/categories_screen.dart';
import '../../features/categories/presentation/category_wallpapers_screen.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/premium/presentation/screens/paywall_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/wallpapers/domain/entities/wallpaper.dart';
import '../../features/wallpapers/presentation/screens/home_screen.dart';
import '../../features/wallpapers/presentation/screens/wallpaper_detail_screen.dart';
import '../constants/app_constants.dart';

GoRouter buildAppRouter({required bool onboardingDone}) {
  return GoRouter(
    initialLocation: onboardingDone ? '/home' : '/onboarding',
    routes: [
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/paywall', builder: (_, __) => const PaywallScreen()),
      GoRoute(
          path: '/auto-wallpaper',
          builder: (_, __) => const AutoWallpaperScreen()),
      GoRoute(
        path: '/detail',
        builder: (_, state) =>
            WallpaperDetailScreen(wallpaper: state.extra as Wallpaper),
      ),
      GoRoute(
        path: '/category/:id',
        builder: (_, state) =>
            CategoryWallpapersScreen(category: state.extra as CategoryMeta),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: navigationShell.goBranch,
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_rounded), label: 'Bosh'),
              NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded), label: 'Bo\'lim'),
              NavigationDestination(
                  icon: Icon(Icons.search_rounded), label: 'Qidiruv'),
              NavigationDestination(
                  icon: Icon(Icons.favorite_rounded), label: 'Sevimli'),
              NavigationDestination(
                  icon: Icon(Icons.person_rounded), label: 'Profil'),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/categories',
                builder: (_, __) => const CategoriesScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/search', builder: (_, __) => const SearchScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/favorites',
                builder: (_, __) => const FavoritesScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/settings', builder: (_, __) => const SettingsScreen())
          ]),
        ],
      ),
    ],
  );
}
