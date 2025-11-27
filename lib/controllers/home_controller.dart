 import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/home_model.dart';
import '../services/favorites_service.dart';

class HomeController extends ChangeNotifier {
  HomeDataModel? _homeData;
  bool _isLoading = true;
  String? _errorMessage;

  HomeDataModel? get homeData => _homeData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final FavoritesService _favoritesService = FavoritesService();
  FavoritesService get favoritesService => _favoritesService;

  HomeController() {
    fetchHomeData();
  }

  // 🔹 HOME DATA FETCH
  Future<void> fetchHomeData() async {
    _isLoading = true;
    _errorMessage = null;

    try {
      final data = await ApiService.fetchHomeData();
      _homeData = data;

      // ✅ Sync Favorite Status
      final lawIdString = data.lawOfTheDay.id.toString();
      if (data.lawOfTheDay.isFavourite) {
        _favoritesService.addFavorite(lawIdString);
      } else {
        _favoritesService.removeFavorite(lawIdString);
      }

    } catch (e) {
      _errorMessage = e.toString();
      print("Home API Error: $_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔹 FAVORITE TOGGLE LOGIC
  Future<void> toggleLawFavorite(int lawId, String lawTitle) async {
    _errorMessage = null;
    final lawIdString = lawId.toString();

    _favoritesService.toggleFavorite(lawIdString);
    notifyListeners();

    print("DEBUG: Toggle request sent for Law ID: $lawId. Current local status flipped.");

    try {
      await ApiService.toggleLawFavorite(lawId);
      print("DEBUG: addLawToFavourite API HIT successful.");

      await fetchHomeData();
    } catch (e) {
      _favoritesService.toggleFavorite(lawIdString);
      _errorMessage = e.toString();
      notifyListeners();
      print("ERROR: Toggle Favorite Failed: $_errorMessage");
    }
  }

  // 🔹 MARK AS READ LOGIC (FIXED ✅)
  Future<void> markLawAsRead(int lawId) async {
    _errorMessage = null;
    print("DEBUG: Mark as Read request sent for Law ID: $lawId");

    try {
      // 1️⃣ API se raw response lo
      final response = await ApiService.markLawAsRead(lawId);
      print("DEBUG: markLawAsRead API response: $response");

      // 2️⃣ Agar sirf message mila (like "Law already marked as read!"), to ignore parsing
      if (response is Map<String, dynamic> && response.containsKey('message')) {
        print("Server Message: ${response['message']}");
      }

      // 3️⃣ Data refresh karo (updated counters ke liye)
      await fetchHomeData();

    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      print("ERROR: Mark as Read Failed: $_errorMessage");
    }
  }
}
