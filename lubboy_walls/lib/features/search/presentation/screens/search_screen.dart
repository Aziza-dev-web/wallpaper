import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/wallpaper_masonry_grid.dart';
import '../../../premium/presentation/providers/premium_provider.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _textController = TextEditingController();
  Timer? _debounce;

  static const _popularTags = [
    'amoled',
    'bmw',
    'naruto',
    'minimal',
    'cosmos',
    'neon',
    'mountains',
  ];

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref
          .read(searchFilterProvider.notifier)
          .update((s) => s.copyWith(keyword: value));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(searchFilterProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final isPro = ref.watch(isProUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Qidiruv')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: TextField(
              controller: _textController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Teg yoki mavzu kiriting (masalan: amoled)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.keyword.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _textController.clear();
                          ref
                              .read(searchFilterProvider.notifier)
                              .update((s) => s.copyWith(keyword: ''));
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.darkCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                ChoiceChip(
                  label: const Text('Barchasi'),
                  selected: filter.isPremium == null,
                  onSelected: (_) => ref
                      .read(searchFilterProvider.notifier)
                      .update((s) => s.copyWith(isPremium: () => null)),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Bepul'),
                  selected: filter.isPremium == false,
                  onSelected: (_) => ref
                      .read(searchFilterProvider.notifier)
                      .update((s) => s.copyWith(isPremium: () => false)),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('👑 PRO'),
                  selected: filter.isPremium == true,
                  onSelected: (_) => ref
                      .read(searchFilterProvider.notifier)
                      .update((s) => s.copyWith(isPremium: () => true)),
                ),
                const SizedBox(width: 14),
                ...AppConstants.filterColorHexes.map((hex) {
                  final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
                  final selected = filter.colorHex == hex;
                  return GestureDetector(
                    onTap: () => ref.read(searchFilterProvider.notifier).update(
                          (s) =>
                              s.copyWith(colorHex: () => selected ? null : hex),
                        ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? AppColors.proGold : Colors.white24,
                          width: selected ? 2.5 : 1,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: _popularTags.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final tag = _popularTags[i];
                return ActionChip(
                  label: Text('#$tag', style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    _textController.text = tag;
                    ref
                        .read(searchFilterProvider.notifier)
                        .update((s) => s.copyWith(keyword: tag));
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: resultsAsync.when(
              loading: () => const ShimmerGrid(),
              error: (_, __) => ErrorStateWidget(
                message: 'Qidiruvda xatolik yuz berdi.',
                onRetry: () => ref.invalidate(searchResultsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: 'Hech narsa topilmadi',
                    subtitle:
                        'Boshqa kalit so\'z yoki filtrlarni sinab ko\'ring.',
                  );
                }

                return WallpaperMasonryGrid(
                  wallpapers: items,
                  userIsPro: isPro,
                  hasMore: false,
                  onLoadMore: () {},
                  onRefresh: () async => ref.invalidate(searchResultsProvider),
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
          ),
        ],
      ),
    );
  }
}
