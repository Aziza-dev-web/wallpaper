import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/wallpaper.dart';

class WallpaperModel extends Wallpaper {
  const WallpaperModel({
    required super.id,
    super.url,
    required super.thumbUrl,
    required super.category,
    required super.tags,
    required super.isPremium,
    required super.downloads,
    required super.createdAt,
    required super.dominantColor,
    required super.resolution,
    required super.author,
  });

  factory WallpaperModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final isPro = data['isPremium'] as bool? ?? false;

    return WallpaperModel(
      id: doc.id,
      url: isPro ? null : data['url'] as String?,
      thumbUrl: data['thumbUrl'] as String? ?? '',
      category: data['category'] as String? ?? 'minimal',
      tags: List<String>.from(data['tags'] ?? const []),
      isPremium: isPro,
      downloads: (data['downloads'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dominantColor: data['dominantColor'] as String? ?? '#0E0E12',
      resolution: data['resolution'] as String? ??
          (isPro ? '4K AMOLED' : 'HD 1080p'),
      author: data['author'] as String? ?? 'Lubboy Studio',
    );
  }
}
