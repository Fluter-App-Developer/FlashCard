// 📄 lib/models/store_data_model.dart

class StoreData {
  final List<Book> completeBooks;
  final bool isPremium;

  StoreData({
    required this.completeBooks,
    required this.isPremium,
  });

  factory StoreData.fromJson(Map<String, dynamic> json) {
    return StoreData(
      isPremium: json['is_premium'] ?? false,
      completeBooks: (json['complete_books'] as List<dynamic>?)
              ?.map((b) => Book.fromJson(b))
              .toList() ??
          [],
    );
  }
}

class Book {
  final int id;
  final String title;
  final String slug;
  final String price;
  final String bookType;
  final String description;
  final bool isPurchased;
  final String image;        // 👈 new field
  final String amazonLink;   // 👈 new field

  Book({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    required this.bookType,
    required this.description,
    required this.isPurchased,
    required this.image,
    required this.amazonLink,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      price: json['price']?.toString() ?? '0',
      bookType: json['book_type'] ?? '',
      description: json['description'] ?? '',
      isPurchased: json['is_purchased'] ?? false,
      image: json['image'] ?? '',                // 👈 added
      amazonLink: json['amazon_link'] ?? '',     // 👈 added
    );
  }
}
