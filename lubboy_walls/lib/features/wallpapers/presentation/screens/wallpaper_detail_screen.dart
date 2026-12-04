import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/admob_service.dart';
import '../../../../core/services/download_limit_service.dart';
import '../../../../core/services/wallpaper_setter_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pro_badge.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../../premium/presentation/providers/premium_provider.dart';
import '../../data/repositories/wallpaper_repository_impl.dart';
import '../../domain/entities/wallpaper.dart';

class WallpaperDetailScreen extends ConsumerStatefulWidget {
  final Wallpaper wallpaper;
  const WallpaperDetailScreen({super.key, required this.wallpaper});

  @override
  ConsumerState<WallpaperDetailScreen> createState() =>
      _WallpaperDetailScreenState();
}

class _WallpaperDetailScreenState extends ConsumerState<WallpaperDetailScreen> {
  bool _hideControls = false;
  bool _isWorking = false;
  double _progress = 0;
  List<Color> _palette = [];

  @override
  void initState() {
    super.initState();
    _extractColors();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isPro = ref.read(isProUserProvider);
      ref.read(adMobServiceProvider).trackWallpaperView(isPro: isPro);
    });
  }

  Future<void> _extractColors() async {
    try {
      final setter = ref.read(wallpaperSetterServiceProvider);
      final colors = await setter.extractPalette(
        CachedNetworkImageProvider(widget.wallpaper.thumbUrl),
      );
      if (mounted) setState(() => _palette = colors);
    } catch (_) {}
  }

  Future<File?> _prepareImageFile({bool withCrop = false}) async {
    setState(() {
      _isWorking = true;
      _progress = 0;
    });

    try {
      final repo = ref.read(wallpaperRepositoryProvider);
      final setter = ref.read(wallpaperSetterServiceProvider);
      final fullUrl = await repo.resolveFullImageUrl(widget.wallpaper);

      File file = await setter.downloadToTemp(
        fullUrl,
        widget.wallpaper.id,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );

      if (withCrop && mounted) {
        final cropped =
            await setter.cropForScreen(file, MediaQuery.of(context).size);
        if (cropped != null) file = cropped;
      }
      return file;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xatolik: $e')),
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  void _showApplySheet() {
    bool cropEnabled = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Fon sifatida o\'rnatish',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ekranga moslab kesish (Crop)'),
                value: cropEnabled,
                onChanged: (v) => setSheetState(() => cropEnabled = v),
              ),
              const Divider(color: Colors.white12),
              _ApplyOptionTile(
                icon: Icons.home_rounded,
                title: 'Asosiy ekran (Home Screen)',
                onTap: () {
                  Navigator.pop(ctx);
                  _applyWallpaper(WallpaperTarget.home, cropEnabled);
                },
              ),
              _ApplyOptionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Qulflangan ekran (Lock Screen)',
                onTap: () {
                  Navigator.pop(ctx);
                  _applyWallpaper(WallpaperTarget.lock, cropEnabled);
                },
              ),
              _ApplyOptionTile(
                icon: Icons.smartphone_rounded,
                title: 'Ikkala ekran uchun',
                onTap: () {
                  Navigator.pop(ctx);
                  _applyWallpaper(WallpaperTarget.both, cropEnabled);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _applyWallpaper(WallpaperTarget target, bool crop) async {
    final file = await _prepareImageFile(withCrop: crop);
    if (file == null) return;

    await ref.read(wallpaperSetterServiceProvider).setWallpaper(file, target);
    await ref
        .read(wallpaperRepositoryProvider)
        .incrementDownloadCount(widget.wallpaper.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fon rasmi muvaffaqiyatli o\'rnatildi!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _downloadWallpaper() async {
    final isPro = ref.read(isProUserProvider);
    final limitService = ref.read(downloadLimitServiceProvider);

    final allowed = await limitService.consumeDownload(isPro: isPro);
    if (!allowed) {
      if (!mounted) return;
      _showLimitDialog();
      return;
    }

    final file = await _prepareImageFile();
    if (file == null) return;

    await ref.read(wallpaperSetterServiceProvider).saveToGallery(file);
    await ref
        .read(wallpaperRepositoryProvider)
        .incrementDownloadCount(widget.wallpaper.id);
    ref.read(downloadedWallpapersProvider.notifier).add(widget.wallpaper);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Galereyaga saqlandi (Lubboy Walls albomi)!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showLimitDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kunlik limit tugadi'),
        content: const Text(
          'Bepul versiyada kuniga 5 ta rasm yuklab olish mumkin. '
          'Cheksiz 4K yuklab olish va reklamasiz foydalanish uchun PRO obunaga o\'ting!',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Yopish')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/paywall');
            },
            child: const Text('👑 PRO olish'),
          ),
        ],
      ),
    );
  }

  Future<void> _share() async {
    final file = await _prepareImageFile();
    if (file != null) {
      await ref.read(wallpaperSetterServiceProvider).shareWallpaper(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFav = ref.watch(isFavoriteProvider(widget.wallpaper.id));

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _hideControls = !_hideControls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'wall_${widget.wallpaper.id}',
              child: CachedNetworkImage(
                imageUrl: widget.wallpaper.url ?? widget.wallpaper.thumbUrl,
                fit: BoxFit.cover,
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _hideControls ? 0 : 1,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        _GlassIconBtn(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => context.pop(),
                        ),
                        const Spacer(),
                        if (widget.wallpaper.isPremium) const ProBadge(),
                        const SizedBox(width: 8),
                        _GlassIconBtn(
                          icon: Icons.share_rounded,
                          onTap: _isWorking ? null : _share,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              left: 16,
              right: 16,
              bottom: _hideControls ? -240 : 24,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.wallpaper.author,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${widget.wallpaper.resolution} • ${widget.wallpaper.downloads} yuklab olish',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_palette.isNotEmpty)
                          Row(
                            children: _palette.map((c) {
                              final hex =
                                  '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
                              return GestureDetector(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: hex));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text('Rang nusxalandi: $hex')),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(left: 5),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white54),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_isWorking) ...[
                      LinearProgressIndicator(
                          value: _progress > 0 ? _progress : null),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        _GlassIconBtn(
                          icon: isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          iconColor: isFav ? AppColors.error : Colors.white,
                          onTap: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(widget.wallpaper),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GradientButton(
                            text: 'Fon qilish',
                            icon: Icons.wallpaper_rounded,
                            onPressed: _isWorking ? null : _showApplySheet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _GlassIconBtn(
                          icon: Icons.download_rounded,
                          onTap: _isWorking ? null : _downloadWallpaper,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassIconBtn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const _GlassIconBtn({
    required this.icon,
    this.iconColor = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.48),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _ApplyOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ApplyOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accentPurple),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}
