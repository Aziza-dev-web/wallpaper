import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../features/wallpapers/domain/entities/wallpaper.dart';
import 'wallpaper_card.dart';

class WallpaperMasonryGrid extends StatefulWidget {
  final List<Wallpaper> wallpapers;
  final bool userIsPro;
  final bool hasMore;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final void Function(Wallpaper wallpaper) onWallpaperTap;

  const WallpaperMasonryGrid({
    super.key,
    required this.wallpapers,
    required this.userIsPro,
    required this.hasMore,
    required this.onLoadMore,
    required this.onRefresh,
    required this.onWallpaperTap,
  });

  @override
  State<WallpaperMasonryGrid> createState() => _WallpaperMasonryGridState();
}

class _WallpaperMasonryGridState extends State<WallpaperMasonryGrid> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 350 &&
        widget.hasMore) {
      widget.onLoadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: MasonryGridView.count(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: widget.wallpapers.length + (widget.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == widget.wallpapers.length) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            );
          }

          final item = widget.wallpapers[index];
          final ratio = switch (index % 4) {
            0 => 0.62,
            1 => 0.78,
            2 => 0.72,
            _ => 0.58,
          };

          return WallpaperCard(
            wallpaper: item,
            userIsPro: widget.userIsPro,
            aspectRatio: ratio,
            onTap: () => widget.onWallpaperTap(item),
          );
        },
      ),
    );
  }
}
