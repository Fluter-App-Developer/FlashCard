// controllers/profile_controller.dart
import 'package:flutter/foundation.dart' show ChangeNotifier, kIsWeb;
import '../models/profile_model.dart';
import '../services/api_service.dart';

class ProfileController extends ChangeNotifier {
  ProfileModel? profileData;
  bool isLoading = false;
  bool isUploading = false;
  String? errorMessage;

  // -----------------------------------------------------------
  // 🔹 LOAD USER PROFILE
  // -----------------------------------------------------------
  Future<void> loadUserProfile() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      // ✅ Fetch profile from API
      profileData = await ApiService.fetchUserProfile();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // -----------------------------------------------------------
  // 🔹 UPLOAD PROFILE IMAGE (Handles both Mobile & Web)
  // -----------------------------------------------------------
  Future<void> uploadProfileImage({
    String? imagePath,
    List<int>? imageBytes,
    String? fileName,
  }) async {
    if (isUploading) return; // Prevent multiple uploads

    try {
      isUploading = true;
      errorMessage = null;
      notifyListeners();

      Map<String, dynamic> response;

      if (kIsWeb && imageBytes != null && fileName != null) {
        // ✅ Web upload
        response = await ApiService.uploadProfileImageWeb(
          fileName: fileName,
          bytes: imageBytes,
        );
      } else if (imagePath != null) {
        // ✅ Mobile/Desktop upload
        response = await ApiService.uploadProfileImage(imagePath);
      } else {
        throw Exception("No image data provided.");
      }

      if (response["success"] == true) {
        // ✅ Refresh user profile after successful upload
        await loadUserProfile();
      } else {
        errorMessage = response["message"] ?? "Failed to upload profile image.";
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }
}
