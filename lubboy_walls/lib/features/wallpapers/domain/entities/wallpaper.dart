import 'package:equatable/equatable.dart';

enum WallpaperFeedType { trending, newest, popular, recommended }

class Wallpaper extends Equatable {
  final String id;
  final String? url;
  final String thumbUrl;
  final String category;
  final List<String> tags;
  final bool isPremium;
  final int downloads;
  final DateTime createdAt;
  final String dominantColor;
  final String resolution;
  final String author;

  const Wallpaper({
    required this.id,
    this.url,
    required this.thumbUrl,
    required this.category,
    required this.tags,
    required this.isPremium,
    required this.downloads,
    required this.createdAt,
    required this.dominantColor,
    required this.resolution,
    required this.author,
  });

  @override
  List<Object?> get props => [id, isPremium, downloads];
}
