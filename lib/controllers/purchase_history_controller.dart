import 'package:flutter/foundation.dart';
import '../../services/api_service.dart';
import '../models/purchase_history_model.dart';

class PurchaseHistoryController extends ChangeNotifier {
  bool isLoading = false;
  List<PurchaseHistory> purchases = [];
  String? errorMessage;

  Future<void> loadPurchaseHistory() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      purchases = await ApiService.fetchPurchaseHistory(); // ✅ no token needed
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
