// lib/models/law_model.dart

class LawModel {
  final int id;
  final String title;
  final String content;
  bool isFavourite; // locally toggle hoga after API response
  bool isRead;      // locally toggle & highlight ke liye

  LawModel({
    required this.id,
    required this.title,
    required this.content,
    required this.isFavourite,
    required this.isRead,
  });

  factory LawModel.fromJson(Map<String, dynamic> json) {
    return LawModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      isFavourite: json['is_favourite'] ?? false,
      isRead: json['is_read'] ?? false, // fallback false agar API na de
    );
  }

  // Optional: convert back to JSON if needed
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'is_favourite': isFavourite,
      'is_read': isRead,
    };
  }
}
