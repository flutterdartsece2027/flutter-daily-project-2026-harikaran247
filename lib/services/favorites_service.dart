import 'package:flutter/foundation.dart';
import '../models/image_model.dart';

class FavoritesService {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  final ValueNotifier<List<ImageModel>> favoritesNotifier = ValueNotifier([]);

  List<ImageModel> get favorites => favoritesNotifier.value;
  int get count => favoritesNotifier.value.length;

  void toggleFavorite(ImageModel image) {
    final currentFavorites = List<ImageModel>.from(favoritesNotifier.value);
    final isFavorite = currentFavorites.any((img) => img.id == image.id);

    if (isFavorite) {
      currentFavorites.removeWhere((img) => img.id == image.id);
    } else {
      final favoriteImage = image.copyWith(isFavorite: true);
      currentFavorites.insert(0, favoriteImage);
    }

    favoritesNotifier.value = currentFavorites;
  }

  bool isFavorite(String imageId) {
    return favoritesNotifier.value.any((img) => img.id == imageId);
  }

  void removeFavorite(String imageId) {
    final currentFavorites = List<ImageModel>.from(favoritesNotifier.value);
    currentFavorites.removeWhere((img) => img.id == imageId);
    favoritesNotifier.value = currentFavorites;
  }
}
