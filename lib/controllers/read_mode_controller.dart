import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReadModeController extends ChangeNotifier {
  String _currentMode = "sequential";
  bool _isLoading = false;
  String? _errorMessage;

  // ✅ Add this field
  int? _selectedBookId;

  String get currentMode => _currentMode;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get selectedBookId => _selectedBookId;

  // -----------------------------------------------------------
  // 🔹 Fetch current read mode from API (on app start or reopen)
  // -----------------------------------------------------------
  Future<void> fetchReadMode() async {
    try {
      final response = await ApiService.getReadMode();
      if (response["success"] == true) {
        _currentMode = response["mode"] ?? "sequential";

        // ✅ optional: set from API if available
        _selectedBookId = response["book_id"] ?? 1;

        print("✅ Current read mode fetched: $_currentMode, bookId=$_selectedBookId");
      }
    } catch (e) {
      print("⚠️ Error fetching read mode: $e");
    }
    notifyListeners();
  }

  // -----------------------------------------------------------
  // 🔹 UPDATE READ MODE (Sequential / Shuffle)
  // -----------------------------------------------------------
  Future<void> updateReadMode(String mode) async {
    if (_isLoading) return; // prevent double-taps

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    print("DEBUG: Updating read mode to: $mode");

    try {
      final response = await ApiService.updateReadMode(mode);
      print("DEBUG: API Response: $response");

      if (response["success"] == true) {
        _currentMode = mode;
        _errorMessage = null;

        // ✅ keep bookId same or reset to 1
        _selectedBookId ??= 1;

        print("✅ Read mode updated successfully → $_currentMode");
      } else {
        _errorMessage = response["message"] ?? "Failed to update read mode.";
        print("⚠️ API Failure: $_errorMessage");
      }
    } catch (e) {
      _errorMessage = e.toString();
      print("🔴 Exception while updating read mode: $_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // -----------------------------------------------------------
  // 🔹 TOGGLE MODE BETWEEN SEQUENTIAL & SHUFFLE
  // -----------------------------------------------------------
  Future<void> toggleReadMode() async {
    final newMode = _currentMode == "sequential" ? "shuffle" : "sequential";
    await updateReadMode(newMode);
  }
}
