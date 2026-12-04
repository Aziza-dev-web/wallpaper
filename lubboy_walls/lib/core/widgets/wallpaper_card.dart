import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../features/wallpapers/domain/entities/wallpaper.dart';
import '../theme/app_colors.dart';
import 'pro_badge.dart';

class WallpaperCard extends StatelessWidget {
  final Wallpaper wallpaper;
  final bool userIsPro;
  final double aspectRatio;
  final VoidCallback onTap;

  const WallpaperCard({
    super.key,
    required this.wallpaper,
    required this.userIsPro,
    required this.aspectRatio,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shouldBlur = wallpaper.isPremium && !userIsPro;

    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: 'wall_${wallpaper.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: wallpaper.thumbUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Shimmer.fromColors(
                    baseColor: AppColors.darkCard,
                    highlightColor: const Color(0xFF2B2B3B),
                    child: Container(color: AppColors.darkCard),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.darkCard,
                    child: const Icon(Icons.broken_image_outlined,
                        color: Colors.white38),
                  ),
                ),
                if (shouldBlur)
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.25),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.proGold, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: AppColors.proGold,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                if (wallpaper.isPremium)
                  const Positioned(
                    top: 10,
                    right: 10,
                    child: ProBadge(compact: true),
                  ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      wallpaper.isPremium ? '4K' : 'HD',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
