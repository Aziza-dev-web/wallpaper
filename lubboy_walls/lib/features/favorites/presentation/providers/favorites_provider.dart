import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_config.dart';
import '../../../wallpapers/domain/entities/wallpaper.dart';

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Wallpaper>>((ref) {
  return FavoritesNotifier();
});

final isFavoriteProvider = Provider.family<bool, String>((ref, id) {
  return ref.watch(favoritesProvider).any((w) => w.id == id);
});

class FavoritesNotifier extends StateNotifier<List<Wallpaper>> {
  FavoritesNotifier() : super(const []);

  Future<void> toggle(Wallpaper wallpaper) async {
    final exists = state.any((w) => w.id == wallpaper.id);
    if (exists) {
      state = state.where((w) => w.id != wallpaper.id).toList();
    } else {
      state = [wallpaper, ...state];
    }

    if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(wallpaper.id);

    if (exists) {
      await doc.delete();
    } else {
      await doc.set({
        'wallpaperId': wallpaper.id,
        'thumbUrl': wallpaper.thumbUrl,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}

final downloadedWallpapersProvider =
    StateNotifierProvider<DownloadedNotifier, List<Wallpaper>>((ref) {
  return DownloadedNotifier();
});

class DownloadedNotifier extends StateNotifier<List<Wallpaper>> {
  DownloadedNotifier() : super(const []);

  void add(Wallpaper w) {
    if (!state.any((item) => item.id == w.id)) {
      state = [w, ...state];
    }
  }
}
