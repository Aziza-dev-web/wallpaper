import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/pro_badge.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/wallpaper_masonry_grid.dart';
import '../../../premium/presentation/providers/premium_provider.dart';
import '../../domain/entities/wallpaper.dart';
import '../providers/home_wallpapers_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _tabs = [
    (type: WallpaperFeedType.trending, label: 'Trend'),
    (type: WallpaperFeedType.newest, label: 'Yangi'),
    (type: WallpaperFeedType.popular, label: 'Mashhur'),
    (type: WallpaperFeedType.recommended, label: 'Tavsiya'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.primaryGradient.createShader(bounds),
              child: const Text(
                'Lubboy Walls',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 21,
                  color: Colors.white,
                ),
              ),
            ),
            if (AppConfig.kTestMode) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentPurple.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'TEST',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!isPro)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => context.push('/paywall'),
                child: const ProBadge(),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.accentPurple,
          dividerColor: Colors.transparent,
          tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children:
                  _tabs.map((tab) => _FeedTabView(feedType: tab.type)).toList(),
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }
}

class _FeedTabView extends ConsumerWidget {
  final WallpaperFeedType feedType;
  const _FeedTabView({required this.feedType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(homeFeedProvider(feedType));
    final isPro = ref.watch(isProUserProvider);

    return feedAsync.when(
      loading: () => const ShimmerGrid(),
      error: (_, __) => ErrorStateWidget(
        message: 'Rasmlarni yuklashda xatolik yuz berdi.',
        onRetry: () => ref.read(homeFeedProvider(feedType).notifier).refresh(),
      ),
      data: (feed) {
        if (feed.items.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.photo_library_outlined,
            title: 'Hozircha rasmlar yo\'q',
            subtitle: 'Tez orada yangi kolleksiyalar qo\'shiladi.',
          );
        }

        return WallpaperMasonryGrid(
          wallpapers: feed.items,
          userIsPro: isPro,
          hasMore: feed.hasMore,
          onLoadMore: () =>
              ref.read(homeFeedProvider(feedType).notifier).loadMore(),
          onRefresh: () =>
              ref.read(homeFeedProvider(feedType).notifier).refresh(),
          onWallpaperTap: (wallpaper) {
            if (wallpaper.isPremium && !isPro) {
              context.push('/paywall');
            } else {
              context.push('/detail', extra: wallpaper);
            }
          },
        );
      },
    );
  }
}
