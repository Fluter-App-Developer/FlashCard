class ProfileModel {
  final int? userFavouritesCount;
  final int? userReadsCount;
  final int? userRemainingCount;
  final double? completionPercentage;
  final bool? isPurchased;
  final ProfileUser? user;

  ProfileModel({
    this.userFavouritesCount,
    this.userReadsCount,
    this.userRemainingCount,
    this.completionPercentage,
    this.isPurchased,
    this.user,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    try {
      print("🟡 ProfileModel raw JSON: $json"); // Debug purpose

      // agar 'user' key milti hai to usko lo, warna direct root data lo
      final userJson = json['user'] ?? json;

      return ProfileModel(
        userFavouritesCount: json['user_favourites_count'] ?? 0,
        userReadsCount: json['user_reads_count'] ?? 0,
        userRemainingCount: json['user_remaining_count'] ?? 0,
        completionPercentage:
            (json['completion_percentage'] ?? 0).toDouble(),
        isPurchased: json['is_purchased'] ?? false,
        user: ProfileUser.fromJson(userJson),
      );
    } catch (e) {
      print("⚠️ ProfileModel.fromJson parse error: $e");
      return ProfileModel(
        userFavouritesCount: 0,
        userReadsCount: 0,
        userRemainingCount: 0,
        completionPercentage: 0,
        isPurchased: false,
        user: ProfileUser(id: 0, name: '', email: '', profileImage: ''),
      );
    }
  }
}

class ProfileUser {
  final int? id;
  final String? name;
  final String? email;
  final String? profileImage;

  ProfileUser({
    this.id,
    this.name,
    this.email,
    this.profileImage,
  });

  factory ProfileUser.fromJson(Map<String, dynamic> json) {
    try {
      return ProfileUser(
        id: json['id'] ?? 0,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        profileImage: json['profile_image']?.toString() ?? '',
      );
    } catch (e) {
      print("⚠️ ProfileUser.fromJson parse error: $e");
      return ProfileUser(
        id: 0,
        name: '',
        email: '',
        profileImage: '',
      );
    }
  }
}
