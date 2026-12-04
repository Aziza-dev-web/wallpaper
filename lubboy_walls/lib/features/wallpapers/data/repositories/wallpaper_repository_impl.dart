import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/wallpaper.dart';
import '../datasources/demo_wallpapers_data.dart';
import '../models/wallpaper_model.dart';

class PaginatedWallpapers {
  final List<Wallpaper> items;
  final DocumentSnapshot? lastDoc;
  final bool hasMore;

  const PaginatedWallpapers({
    required this.items,
    required this.lastDoc,
    required this.hasMore,
  });
}

final wallpaperRepositoryProvider = Provider<WallpaperRepositoryImpl>((ref) {
  return WallpaperRepositoryImpl();
});

class WallpaperRepositoryImpl {
  bool get _useDemo => AppConfig.kTestMode || !AppConfig.isFirebaseReady;

  CollectionReference get _col =>
      FirebaseFirestore.instance.collection('wallpapers');

  Future<PaginatedWallpapers> fetchFeed({
    required WallpaperFeedType feedType,
    DocumentSnapshot? startAfter,
  }) async {
    if (_useDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      final list = List<Wallpaper>.from(demoWallpapers);
      switch (feedType) {
        case WallpaperFeedType.trending:
          list.sort((a, b) => b.downloads.compareTo(a.downloads));
        case WallpaperFeedType.newest:
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        case WallpaperFeedType.popular:
          list.sort((a, b) => b.downloads.compareTo(a.downloads));
        case WallpaperFeedType.recommended:
          list.sort((a, b) => (b.isPremium ? 1 : 0).compareTo(a.isPremium ? 1 : 0));
      }
      return PaginatedWallpapers(items: list, lastDoc: null, hasMore: false);
    }

    Query query = _col;
    switch (feedType) {
      case WallpaperFeedType.trending:
        query = query.orderBy('weeklyDownloads', descending: true);
      case WallpaperFeedType.newest:
        query = query.orderBy('createdAt', descending: true);
      case WallpaperFeedType.popular:
        query = query.orderBy('downloads', descending: true);
      case WallpaperFeedType.recommended:
        query = query
            .where('isFeatured', isEqualTo: true)
            .orderBy('createdAt', descending: true);
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snap = await query.limit(AppConstants.pageSize).get();
    final items = snap.docs.map(WallpaperModel.fromFirestore).toList();

    return PaginatedWallpapers(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == AppConstants.pageSize,
    );
  }

  Future<PaginatedWallpapers> searchWallpapers({
    String? keyword,
    String? category,
    String? colorHex,
    bool? isPremium,
    DocumentSnapshot? startAfter,
  }) async {
    if (_useDemo) {
      final kw = keyword?.trim().toLowerCase() ?? '';
      final filtered = demoWallpapers.where((w) {
        if (category != null && category.isNotEmpty && w.category != category) {
          return false;
        }
        if (isPremium != null && w.isPremium != isPremium) return false;
        if (colorHex != null &&
            colorHex.isNotEmpty &&
            w.dominantColor.toUpperCase() != colorHex.toUpperCase()) {
          return false;
        }
        if (kw.isNotEmpty) {
          final inTags = w.tags.any((t) => t.toLowerCase().contains(kw));
          final inCat = w.category.toLowerCase().contains(kw);
          final inAuthor = w.author.toLowerCase().contains(kw);
          if (!inTags && !inCat && !inAuthor) return false;
        }
        return true;
      }).toList();

      return PaginatedWallpapers(
        items: filtered,
        lastDoc: null,
        hasMore: false,
      );
    }

    Query query = _col;
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (isPremium != null) {
      query = query.where('isPremium', isEqualTo: isPremium);
    }
    if (colorHex != null && colorHex.isNotEmpty) {
      query = query.where('dominantColor', isEqualTo: colorHex);
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      query = query.where('tags', arrayContains: keyword.trim().toLowerCase());
    }

    query = query.orderBy('createdAt', descending: true);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snap = await query.limit(AppConstants.pageSize).get();
    final items = snap.docs.map(WallpaperModel.fromFirestore).toList();

    return PaginatedWallpapers(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == AppConstants.pageSize,
    );
  }

  Future<String> resolveFullImageUrl(Wallpaper wallpaper) async {
    if (_useDemo) {
      return wallpaper.url ?? wallpaper.thumbUrl;
    }

    if (!wallpaper.isPremium && wallpaper.url != null) {
      return wallpaper.url!;
    }

    final callable =
        FirebaseFunctions.instance.httpsCallable('getPremiumWallpaperUrl');
    final result = await callable.call<Map<String, dynamic>>({
      'wallpaperId': wallpaper.id,
    });

    final signedUrl = result.data['url'] as String?;
    if (signedUrl == null || signedUrl.isEmpty) {
      throw Exception('Premium obuna tasdiqlanmadi.');
    }
    return signedUrl;
  }

  Future<void> incrementDownloadCount(String wallpaperId) async {
    if (_useDemo) return;
    await _col.doc(wallpaperId).update({
      'downloads': FieldValue.increment(1),
      'weeklyDownloads': FieldValue.increment(1),
    });
  }
}
