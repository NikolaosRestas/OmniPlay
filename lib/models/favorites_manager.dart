import 'package:omni_play_app/models/media_item.dart';

class FavoritesManager {
  final List<MediaItem> _favorites = [];

  List<MediaItem> get favorites => List.unmodifiable(_favorites);

  void toggleFavorite(MediaItem item) {
    if (isFavorite(item)) {
      _favorites.removeWhere((m) => m.title == item.title);
    } else {
      _favorites.add(item);
    }
  }

  bool isFavorite(MediaItem item) =>
      _favorites.any((m) => m.title == item.title);
}

// Global instance to access everywhere
final favoritesManager = FavoritesManager();