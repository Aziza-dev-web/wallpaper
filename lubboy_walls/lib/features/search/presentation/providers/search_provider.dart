import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../wallpapers/data/repositories/wallpaper_repository_impl.dart';
import '../../../wallpapers/domain/entities/wallpaper.dart';

class SearchFilter {
  final String keyword;
  final String? category;
  final String? colorHex;
  final bool? isPremium;

  const SearchFilter({
    this.keyword = '',
    this.category,
    this.colorHex,
    this.isPremium,
  });

  SearchFilter copyWith({
    String? keyword,
    String? Function()? category,
    String? Function()? colorHex,
    bool? Function()? isPremium,
  }) {
    return SearchFilter(
      keyword: keyword ?? this.keyword,
      category: category != null ? category() : this.category,
      colorHex: colorHex != null ? colorHex() : this.colorHex,
      isPremium: isPremium != null ? isPremium() : this.isPremium,
    );
  }
}

final searchFilterProvider =
    StateProvider<SearchFilter>((ref) => const SearchFilter());

final searchResultsProvider =
    FutureProvider.autoDispose<List<Wallpaper>>((ref) async {
  final filter = ref.watch(searchFilterProvider);
  final repo = ref.read(wallpaperRepositoryProvider);

  final page = await repo.searchWallpapers(
    keyword: filter.keyword,
    category: filter.category,
    colorHex: filter.colorHex,
    isPremium: filter.isPremium,
  );
  return page.items;
});
