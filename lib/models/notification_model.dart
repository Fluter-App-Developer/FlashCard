class NotificationItem {
  final String userId;
  final String title;
  final String message;
  final String createdAt;
  final String? readAt;
  final String? page;

  NotificationItem({
    required this.userId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
    this.page,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      userId: json["user_id"].toString(),
      title: json["title"] ?? "",
      message: json["message"] ?? "",
      createdAt: json["created_at"] ?? "",
      readAt: json["read_at"],
      page: json["page"],
    );
  }
}

class NotificationModel {
  final List<NotificationItem> notifications;

  NotificationModel({required this.notifications});

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json["notifications"] ?? [];
    return NotificationModel(
      notifications: list.map((e) => NotificationItem.fromJson(e)).toList(),
    );
  }
}
