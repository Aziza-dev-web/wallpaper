import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/wallpaper_masonry_grid.dart';
import '../../../l10n/locale_provider.dart';
import '../../premium/presentation/providers/premium_provider.dart';
import '../../wallpapers/data/repositories/wallpaper_repository_impl.dart';

final categoryWallpapersProvider =
    FutureProvider.family.autoDispose((ref, String categoryId) {
  return ref
      .read(wallpaperRepositoryProvider)
      .searchWallpapers(category: categoryId);
});

class CategoryWallpapersScreen extends ConsumerWidget {
  final CategoryMeta category;
  const CategoryWallpapersScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider).languageCode;
    final asyncData = ref.watch(categoryWallpapersProvider(category.id));
    final isPro = ref.watch(isProUserProvider);

    return Scaffold(
      appBar: AppBar(title: Text(category.title(lang))),
      body: asyncData.when(
        loading: () => const ShimmerGrid(),
        error: (_, __) => ErrorStateWidget(
          message: 'Kategoriya rasmlarini yuklab bo\'lmadi.',
          onRetry: () =>
              ref.invalidate(categoryWallpapersProvider(category.id)),
        ),
        data: (result) {
          if (result.items.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.image_search_rounded,
              title: 'Bu kategoriyada rasm topilmadi',
              subtitle: 'Boshqa kategoriyalarni ko\'rib chiqing.',
            );
          }

          return WallpaperMasonryGrid(
            wallpapers: result.items,
            userIsPro: isPro,
            hasMore: false,
            onLoadMore: () {},
            onRefresh: () async =>
                ref.invalidate(categoryWallpapersProvider(category.id)),
            onWallpaperTap: (wall) {
              if (wall.isPremium && !isPro) {
                context.push('/paywall');
              } else {
                context.push('/detail', extra: wall);
              }
            },
          );
        },
      ),
    );
  }
}
