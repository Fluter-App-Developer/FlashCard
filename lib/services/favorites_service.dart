import 'package:flutter/material.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  final Set<String> _favorites = {};

  Set<String> get favorites => _favorites;

  bool isFavorite(String lawId) => _favorites.contains(lawId);

  void toggleFavorite(String lawId) {
    if (_favorites.contains(lawId)) {
      _favorites.remove(lawId);
    } else {
      _favorites.add(lawId);
    }
    notifyListeners();
  }

  void addFavorite(String lawId) {
    if (!_favorites.contains(lawId)) {
      _favorites.add(lawId);
      notifyListeners();
    }
  }

  void removeFavorite(String lawId) {
    if (_favorites.contains(lawId)) {
      _favorites.remove(lawId);
      notifyListeners();
    }
  }

  int get favoriteCount => _favorites.length;
}
