// lib/models/home_data_model.dart 
class LawOfTheDay {
  final int id;
  final String name;
  final String content;
  final bool isFavourite;

  LawOfTheDay({
    required this.id,
    required this.name,
    required this.content,
    required this.isFavourite,
  });

  factory LawOfTheDay.fromJson(Map<String, dynamic> json) {
    return LawOfTheDay(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      content: json['content'] ?? '',
      // ⚠️ FIX #1: Key ka naam API me "is_favourite" hai (underscore ke sath)
      isFavourite: json['is_favourite'] ?? false,
    );
  }
}

// ---------------------------------------------------------

class HomeDataModel {
  final int userFavouritesCount;
  final int userReadsCount;
  final int userRemainingCount;
  final bool isPurchased;
  final LawOfTheDay lawOfTheDay;

  HomeDataModel({
    required this.userFavouritesCount,
    required this.userReadsCount,
    required this.userRemainingCount,
    required this.isPurchased,
    required this.lawOfTheDay,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      // ✅ FIX #2: Default value safety added + correct keys
      userFavouritesCount: json['user_favourites_count'] ?? 0,
      userReadsCount: json['user_reads_count'] ?? 0,
      userRemainingCount: json['user_remaining_count'] ?? 0,
      isPurchased: json['is_purchased'] ?? false,
      // isPurchased: true,
      lawOfTheDay: LawOfTheDay.fromJson(json['law_of_the_day'] ?? {}),
    );
  }
}