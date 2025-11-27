import 'package:get/get.dart';
import '../models/law_data_model.dart';
import '../services/api_service.dart';

class LawsController extends GetxController {
  var lawsList = <LawModel>[].obs;
  var currentReadMode = 'sequential'.obs; // 🔹 Track current read mode
  var isPurchased = false.obs; // 🔹 Track purchase status

  Future<void> fetchLaws(int bookId, {bool showLoader = true}) async {
    try {
      if (showLoader) print("Fetching laws for book ID: $bookId");

      final response = await ApiService.fetchLawsByBookId(bookId);

      // ✅ Extract both purchase info & law list
      isPurchased.value = response["is_purchased"] == true;
      final rawLaws = response["laws"] ?? [];

      // ✅ Convert each item to LawModel
      lawsList.value = List<LawModel>.from(
        rawLaws.map((e) => LawModel.fromJson(e)),
      );

      print("✅ Laws fetched successfully: ${lawsList.length}");
    } catch (e) {
      print("❌ Error fetching laws: $e");
      lawsList.clear();
    }
  }

  Future<void> markAsRead(LawModel law) async {
    try {
      law.isRead = !law.isRead;
      await ApiService.markLawAsRead(law.id);
    } catch (e) {
      print("❌ Error marking law as read: $e");
      law.isRead = !law.isRead;
    }
  }

  Future<void> toggleFavourite(LawModel law) async {
    try {
      law.isFavourite = !law.isFavourite;
      await ApiService.toggleLawFavorite(law.id);
    } catch (e) {
      print("❌ Error toggling favourite: $e");
      law.isFavourite = !law.isFavourite;
    }
  }

  // 🔹 Call this when mode changes from Settings
  void updateReadMode(String mode, int bookId) async {
    if (currentReadMode.value != mode) {
      currentReadMode.value = mode;
      print("🔄 Read mode changed to: $mode");
      await fetchLaws(bookId, showLoader: false);
    }
  }
}
