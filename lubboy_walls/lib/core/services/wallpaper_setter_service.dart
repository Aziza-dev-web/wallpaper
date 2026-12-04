import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_colors.dart';

enum WallpaperTarget { home, lock, both }

final wallpaperSetterServiceProvider =
    Provider((ref) => WallpaperSetterService());

class WallpaperSetterService {
  static const _channel = MethodChannel('uz.lubboy.walls/wallpaper');
  final Dio _dio = Dio();

  Future<File> downloadToTemp(
    String url,
    String id, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/wall_$id.jpg');

    await _dio.download(
      url,
      file.path,
      onReceiveProgress: (received, total) {
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      },
    );
    return file;
  }

  Future<File?> cropForScreen(File imageFile, Size screenSize) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      aspectRatio: CropAspectRatio(
        ratioX: screenSize.width,
        ratioY: screenSize.height,
      ),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Ekranga moslash',
          toolbarColor: AppColors.darkBackground,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.accentPurple,
          lockAspectRatio: true,
        ),
      ],
    );
    return cropped != null ? File(cropped.path) : null;
  }

  Future<void> setWallpaper(File file, WallpaperTarget target) async {
    final flag = switch (target) {
      WallpaperTarget.home => 1, // WallpaperManager.FLAG_SYSTEM
      WallpaperTarget.lock => 2, // WallpaperManager.FLAG_LOCK
      WallpaperTarget.both => 3, // FLAG_SYSTEM | FLAG_LOCK
    };
    await _channel.invokeMethod('setWallpaper', {
      'path': file.path,
      'flag': flag,
    });
  }

  Future<void> saveToGallery(File file) async {
    await Gal.putImage(file.path, album: 'Lubboy Walls');
  }

  Future<void> shareWallpaper(File file) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Lubboy Walls ilovasidan ajoyib fon rasmi!',
    );
  }

  Future<List<Color>> extractPalette(ImageProvider provider) async {
    final generator = await PaletteGenerator.fromImageProvider(
      provider,
      maximumColorCount: 6,
    );
    return generator.colors.take(5).toList();
  }
}
