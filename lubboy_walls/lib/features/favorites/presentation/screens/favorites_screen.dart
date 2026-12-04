import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/wallpaper_masonry_grid.dart';
import '../../../premium/presentation/providers/premium_provider.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final downloads = ref.watch(downloadedWallpapersProvider);
    final isPro = ref.watch(isProUserProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saqlanganlar'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Sevimlilar'),
              Tab(text: 'Yuklab olinganlar'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            favorites.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.favorite_border_rounded,
                    title: 'Sevimlilar bo\'sh',
                    subtitle: 'Yoqqan fon rasmlariga yurakcha bosing.',
                  )
                : WallpaperMasonryGrid(
                    wallpapers: favorites,
                    userIsPro: isPro,
                    hasMore: false,
                    onLoadMore: () {},
                    onRefresh: () async {},
                    onWallpaperTap: (w) => context.push('/detail', extra: w),
                  ),
            downloads.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.download_done_rounded,
                    title: 'Yuklab olinganlar yo\'q',
                    subtitle:
                        'Galereyaga saqlangan rasmlaringiz shu yerda ko\'rinadi.',
                  )
                : WallpaperMasonryGrid(
                    wallpapers: downloads,
                    userIsPro: isPro,
                    hasMore: false,
                    onLoadMore: () {},
                    onRefresh: () async {},
                    onWallpaperTap: (w) => context.push('/detail', extra: w),
                  ),
          ],
        ),
      ),
    );
  }
}
