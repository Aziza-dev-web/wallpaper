import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/wallpapers/data/datasources/demo_wallpapers_data.dart';
import '../config/app_config.dart';

class AutoWallpaperScheduler {
  static const _channel = MethodChannel('uz.lubboy.walls/wallpaper');

  static Future<void> schedule({
    required Duration frequency,
    required String category,
    required int targetScreen,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_wall_enabled', true);
    await prefs.setString('auto_wall_category', category);
    await prefs.setInt('auto_wall_target', targetScreen);
    await prefs.setInt('auto_wall_hours', frequency.inHours);
  }

  static Future<void> cancel() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_wall_enabled', false);
  }

  /// Tanlangan kategoriyadan tasodifiy fon rasmini yuklab, darhol ekranga o'rnatadi
  static Future<void> applyRandomWallpaperNow({
    String? category,
    int? targetScreen,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cat = category ?? prefs.getString('auto_wall_category') ?? 'amoled';
    final target = targetScreen ?? prefs.getInt('auto_wall_target') ?? 3;

    String? imageUrl;
    if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) {
      final candidates =
          demoWallpapers.where((w) => w.category == cat).toList();
      final pool = candidates.isNotEmpty ? candidates : demoWallpapers;
      final chosen = pool[Random().nextInt(pool.length)];
      imageUrl = chosen.url ?? chosen.thumbUrl;
    } else {
      final snap = await FirebaseFirestore.instance
          .collection('wallpapers')
          .where('category', isEqualTo: cat)
          .limit(30)
          .get();

      if (snap.docs.isEmpty) return;
      final randomDoc = snap.docs[Random().nextInt(snap.docs.length)];
      imageUrl =
          (randomDoc.data()['url'] ?? randomDoc.data()['thumbUrl']) as String;
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/auto_wall.jpg');
    await Dio().download(imageUrl, file.path);

    await _channel.invokeMethod('setWallpaper', {
      'path': file.path,
      'flag': target,
    });
  }
}
