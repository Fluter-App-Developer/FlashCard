import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/api_service.dart';


class NotificationsController extends ChangeNotifier {
  List<NotificationItem> notifications = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchNotifications() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await ApiService.fetchUserNotifications();
      notifications = data.notifications;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
