class PurchaseHistory {
  final int id;
  final String paymentType;
  final String amount;
  final String paymentStatus;
  final String? book; // will always be safe to read as string
  final String purchaseDate;

  PurchaseHistory({
    required this.id,
    required this.paymentType,
    required this.amount,
    required this.paymentStatus,
    this.book,
    required this.purchaseDate,
  });

  factory PurchaseHistory.fromJson(Map<String, dynamic> json) {
    // Handle the 'book' field which can be null, string, or map
    final bookData = json['book'];
    String? bookTitle;

    if (bookData is Map<String, dynamic>) {
      // If book is an object
      bookTitle = bookData['title'] ?? 'Unknown Book';
    } else if (bookData is String) {
      // If backend ever sends book as string
      bookTitle = bookData;
    } else {
      // If book is null or unknown format
      bookTitle = 'Unknown Book';
    }

    return PurchaseHistory(
      id: json['id'] ?? 0,
      paymentType: json['payment_type'] ?? '',
      amount: json['amount']?.toString() ?? '',
      paymentStatus: json['payment_status'] ?? '',
      book: bookTitle,
      purchaseDate: json['purchase_date'] ?? '',
    );
  }
}
