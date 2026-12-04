import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/wallpaper_repository_impl.dart';
import '../../domain/entities/wallpaper.dart';

class FeedState {
  final List<Wallpaper> items;
  final DocumentSnapshot? lastDoc;
  final bool hasMore;
  final bool isLoadingMore;

  const FeedState({
    this.items = const [],
    this.lastDoc,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  FeedState copyWith({
    List<Wallpaper>? items,
    DocumentSnapshot? lastDoc,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return FeedState(
      items: items ?? this.items,
      lastDoc: lastDoc ?? this.lastDoc,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final homeFeedProvider = AsyncNotifierProvider.family<HomeFeedNotifier,
    FeedState, WallpaperFeedType>(HomeFeedNotifier.new);

class HomeFeedNotifier
    extends FamilyAsyncNotifier<FeedState, WallpaperFeedType> {
  @override
  Future<FeedState> build(WallpaperFeedType arg) async {
    final repo = ref.read(wallpaperRepositoryProvider);
    final result = await repo.fetchFeed(feedType: arg);
    return FeedState(
      items: result.items,
      lastDoc: result.lastDoc,
      hasMore: result.hasMore,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final repo = ref.read(wallpaperRepositoryProvider);
      final result = await repo.fetchFeed(
        feedType: arg,
        startAfter: current.lastDoc,
      );
      state = AsyncData(current.copyWith(
        items: [...current.items, ...result.items],
        lastDoc: result.lastDoc,
        hasMore: result.hasMore,
        isLoadingMore: false,
      ));
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build(arg));
  }
}
