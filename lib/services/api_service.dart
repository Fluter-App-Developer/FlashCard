  import 'dart:convert';
  import 'package:ebook_app/models/purchase_history_model.dart';
import 'package:flutter/material.dart';
  import 'package:http/http.dart' as http;
  import 'package:shared_preferences/shared_preferences.dart';

  import '../models/store_data_model.dart';
  import '../models/home_model.dart';
  import '../models/profile_model.dart';
  import '../models/notification_model.dart';

  class ApiService {
    static const String baseUrl = "https://ebook.hawkhorizon.com/api";

    // -----------------------------------------------------------
  // 🔹 AUTH HELPERS
  // -----------------------------------------------------------
  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _getAuthHeaders({bool isJson = true}) async {
    final token = await _getAuthToken();
    final Map<String, String> headers = {
      'Authorization': 'Bearer $token',
    };
    if (isJson) headers['Content-Type'] = 'application/json';
    return headers;
  }
// -----------------------------------------------------------
// 🔹 AUTHENTICATION APIs
// -----------------------------------------------------------
static Future<Map<String, dynamic>> registerUser({
  required String name,
  required String email,
  required String phone,
  required String password,
  required bool termsAccepted,
}) async {
  final url = Uri.parse("$baseUrl/register");

  if (!termsAccepted) {
    return {
      "success": false,
      "message": "Please accept terms and conditions before signing up."
    };
  }

  final body = {
    "name": name,
    "email": email,
    "phone": phone,
    "password": password,
    "terms": "on"
  };

  try {
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);
    print("🟢 Register API Response: $data");

    // ✅ Return entire response if validation or custom error exists
    if (response.statusCode == 422 || data["message"] == "Validation Error!") {
      // Laravel validation errors
      return {
        "success": false,
        "message": data["message"],
        "errors": data["errors"],
      };
    }

    // ✅ Success Case
    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data["token"] != null) {
      return {
        "success": true,
        "message": data["message"] ?? "Registration successful!",
        "user": data["user"],
        "token": data["token"],
      };
    }

    // ✅ Fallback for any other response
    return {
      "success": false,
      "message": data["message"] ?? "Registration failed.",
    };
  } catch (e) {
    print("🔴 Register API Exception: $e");
    return {
      "success": false,
      "message": "Network error. Please check your internet.",
    };
  }
}


  // -----------------------------------------------------------
  // 🔹 LOGIN USER (UPDATED WITH FCM TOKEN)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
    String? fcmToken, // 👈 FCM token optional parameter
  }) async {
    final url = Uri.parse("$baseUrl/login");

    // ✅ Backend ke format me JSON body — Laravel expects "fcm_token"
    final body = {
      "email": email,
      "password": password,
      "fcm_token": fcmToken, // 👈 Correct key for backend
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      print("🟢 Login API Response: $data"); // Debugging purpose

      if (response.statusCode == 200 && data["token"] != null) {
        return {
          "success": true,
          "message": data["message"] ?? "Login successful!",
          "user": data["user"],
          "token": data["token"],
        };
      } else {
        return {"success": false, "message": data["message"] ?? "Login failed."};
      }
    } catch (e) {
      print("🔴 Login API Error: $e");
      return {"success": false, "message": "Network error. Please check your internet."};
    }
  }


    // -----------------------------------------------------------
    // 🔹 HOME APIs
    // -----------------------------------------------------------
    static Future<HomeDataModel> fetchHomeData() async {
      final url = Uri.parse("$baseUrl/user/home");
      final headers = await _getAuthHeaders();

      if (headers['Authorization'] == null) throw Exception('Authorization Error');

      try {
        final response = await http.get(url, headers: headers);
        if (response.statusCode == 200) {
          final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
          return HomeDataModel.fromJson(jsonResponse);
        } else {
          final data = jsonDecode(response.body);
          throw Exception(data["message"] ?? 'Failed to load home data. Status: ${response.statusCode}');
        }
      } catch (e) {
        throw Exception('Network error while fetching home data: $e');
      }
    }

    static Future<Map<String, dynamic>> toggleLawFavorite(int lawId) async {
      final url = Uri.parse("$baseUrl/user/add-favourite/$lawId");
      final headers = await _getAuthHeaders();

      if (headers['Authorization'] == null) throw Exception('Authorization Error');

      try {
        final response = await http.get(url, headers: headers);
        final data = jsonDecode(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          return {"success": true, "message": data["message"] ?? "Action successful."};
        } else {
          throw Exception(data["message"] ?? "Failed to update favorite status. Status: ${response.statusCode}");
        }
      } catch (e) {
        throw Exception('Network error while updating favorite status: $e');
      }
    }

    // -----------------------------------------------------------
  // 🔹 MARK LAW AS READ API (Clean + consistent error handling)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> markLawAsRead(int lawId) async {
    final url = Uri.parse("$baseUrl/user/mark-read/$lawId");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) throw Exception('Authorization Error');

    try {
      final response = await http.get(url, headers: headers);
      dynamic data;

      try {
        data = jsonDecode(response.body);
      } on FormatException {
        String snippet = response.body.length > 50
            ? response.body.substring(0, 50) + "..."
            : response.body;
        throw Exception(
          'Server responded with non-JSON format (Status: ${response.statusCode}). Body: $snippet',
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"] ?? "Law marked as read successfully.",
        };
      } else {
        throw Exception(
          data["message"] ?? "Failed to mark law as read. Status: ${response.statusCode}",
        );
      }
    } catch (e) {
      throw Exception("Network error while marking law as read: $e");
    }
  }

 // -----------------------------------------------------------
// 🔹 STORE APIs (Fixed & Safe for both List / Map responses)
// -----------------------------------------------------------
static Future<StoreData> fetchStoreData() async {
  final url = Uri.parse("$baseUrl/user/store");
  final headers = await _getAuthHeaders();

  // 🧩 Auth check
  if (headers['Authorization'] == null) {
    throw Exception('Authorization token missing. Please log in again.');
  }

  try {
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final dynamic data = jsonDecode(response.body);

      // ✅ Handle both Map and List API formats
      final Map<String, dynamic> parsed = 
          (data is List && data.isNotEmpty) ? data.first as Map<String, dynamic> 
                                            : data as Map<String, dynamic>;

      return StoreData.fromJson(parsed);
    } else {
      // 🧩 Handle API error gracefully
      final dynamic error = jsonDecode(response.body);
      final errorMsg = (error is Map && error.containsKey('message'))
          ? error['message']
          : "Failed to fetch store data (${response.statusCode}).";

      throw Exception(errorMsg);
    }
  } catch (e) {
    throw Exception("❌ Network error while fetching store data: $e");
  }
}

  // -----------------------------------------------------------
  // 🔹 Update Store Data after Checkout (Refetch latest state)
  // -----------------------------------------------------------
  static Future<StoreData> updateStoreAfterCheckout() async {
    final url = Uri.parse("$baseUrl/user/store");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) {
      throw Exception('Authorization token missing.');
    }

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        return StoreData.fromJson(jsonResponse);
      } else {
        final Map<String, dynamic> error = jsonDecode(response.body);
        throw Exception(error["message"] ?? "Failed to refresh store data.");
      }
    } catch (e) {
      throw Exception("❌ Network error while updating store data: $e");
    }
  }

    // -----------------------------------------------------------
    // 🔹 PROFILE API
    // -----------------------------------------------------------
    static Future<ProfileModel> fetchUserProfile() async {
      final url = Uri.parse("$baseUrl/user/profile");
      final headers = await _getAuthHeaders();

      if (headers['Authorization'] == null) throw Exception('Authorization Error');

      try {
        final response = await http.get(url, headers: headers);
        if (response.statusCode == 200) {
          final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
          return ProfileModel.fromJson(jsonResponse);
        } else {
          final data = jsonDecode(response.body);
          throw Exception(data["message"] ?? 'Failed to load profile data. Status: ${response.statusCode}');
        }
      } catch (e) {
        throw Exception('Network error while fetching profile data: $e');
      }
    }

    // -----------------------------------------------------------
  // 🔹 UPLOAD PROFILE IMAGE API (for Mobile/Desktop)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> uploadProfileImage(String imagePath) async {
    final url = Uri.parse("$baseUrl/user/profile-image/store");
    final token = await _getAuthToken();

    if (token == null) {
      return {"success": false, "message": "Authorization token not found."};
    }

    try {
      final request = http.MultipartRequest('POST', url)
        ..headers['Authorization'] = 'Bearer $token'
        ..files.add(await http.MultipartFile.fromPath('profile_image', imagePath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"] ?? "Profile image updated successfully.",
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Failed to update profile image.",
          "errors": data["errors"],
        };
      }
    } catch (e) {
      print("🔴 Error uploading profile image: $e");
      return {"success": false, "message": "Network error: $e"};
    }
  }


  // -----------------------------------------------------------
  // 🔹 UPLOAD PROFILE IMAGE API (for Web - using bytes)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> uploadProfileImageWeb({
    required String fileName,
    required List<int> bytes,
  }) async {
    final url = Uri.parse("$baseUrl/user/profile-image/store");
    final token = await _getAuthToken();

    if (token == null) {
      return {"success": false, "message": "Authorization token not found."};
    }

    try {
      final request = http.MultipartRequest('POST', url)
        ..headers['Authorization'] = 'Bearer $token'
        ..files.add(http.MultipartFile.fromBytes(
          'profile_image',
          bytes,
          filename: fileName,
        ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"] ?? "Profile image updated successfully.",
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Failed to update profile image.",
          "errors": data["errors"],
        };
      }
    } catch (e) {
      print("🔴 Error uploading profile image (web): $e");
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // -----------------------------------------------------------
  // 🔹 GET CURRENT READ MODE API
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> getReadMode() async {
    final url = Uri.parse("$baseUrl/user/get-read-mode");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) {
      throw Exception('Authorization Error');
    }

    try {
      final response = await http.get(url, headers: headers);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": data["success"] ?? true,
          "mode": data["data"]?["mode"] ?? "sequential", // backend key ke hisab se adjust kar lena
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Failed to fetch read mode."
        };
      }
    } catch (e) {
      throw Exception("Network error while fetching read mode: $e");
    }
  }


  // -----------------------------------------------------------
  // 🔹 UPDATE READ MODE API (Sequential / Shuffle)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> updateReadMode(String mode) async {
    final url = Uri.parse("$baseUrl/user/update-read-mode/$mode");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) throw Exception('Authorization Error');

    try {
      final response = await http.get(url, headers: headers);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": data["success"] ?? true,
          "message": data["message"] ?? "Read mode updated successfully."
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Failed to update read mode."
        };
      }
    } catch (e) {
      throw Exception("Network error while updating read mode: $e");
    }
  }

    // -----------------------------------------------------------
    // 🔹 NOTIFICATIONS API
    // -----------------------------------------------------------
    static Future<NotificationModel> fetchUserNotifications() async {
      final url = Uri.parse("$baseUrl/user/notifications");
      final headers = await _getAuthHeaders();

      if (headers['Authorization'] == null) throw Exception('Authorization Error');

      try {
        final response = await http.get(url, headers: headers);
        if (response.statusCode == 200) {
          final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
          return NotificationModel.fromJson(jsonResponse);
        } else {
          final data = jsonDecode(response.body);
          throw Exception(data["message"] ?? 'Failed to load notifications. Status: ${response.statusCode}');
        }
      } catch (e) {
        throw Exception('Network error while fetching notifications: $e');
      }
    }

  // -----------------------------------------------------------
  // 🔹 PURCHASE HISTORY API (Updated with Auth Headers)
  // -----------------------------------------------------------
  static Future<List<PurchaseHistory>> fetchPurchaseHistory() async {
    final url = Uri.parse("$baseUrl/user/purchase-history");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) throw Exception('Authorization Error');

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List purchases = (data['purchases'] ?? []) as List;

        return purchases
            .map((e) => PurchaseHistory.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data["message"] ?? "Failed to load purchase history");
      }
    } catch (e) {
      throw Exception("Network error while fetching purchase history: $e");
    }
  }


  
    // -----------------------------------------------------------
  // 🔹 BOOKS API
  // -----------------------------------------------------------
  static Future<List<Map<String, dynamic>>> fetchBooks() async {
    final url = Uri.parse("$baseUrl/user/books");
    final headers = await _getAuthHeaders();

    if (headers['Authorization'] == null) throw Exception('Authorization Error');

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> books = data["books"] ?? [];
        return books.map((book) => Map<String, dynamic>.from(book)).toList();
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data["message"] ?? "Failed to fetch books. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error while fetching books: $e");
    }
  }
  // -----------------------------------------------------------
  // 🔹 LAWS BY BOOK API (Updated with is_read & is_favourite safety)
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>> fetchLawsByBookId(int bookId) async {
  final url = Uri.parse("$baseUrl/user/books/$bookId");
  final headers = await _getAuthHeaders();

  if (headers['Authorization'] == null) throw Exception('Authorization Error');

  try {
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> laws = data["laws"] ?? [];

      // ✅ Format each law safely
      final formattedLaws = laws.map((law) {
        final Map<String, dynamic> l = Map<String, dynamic>.from(law);
        l['is_read'] = l['is_read'] ?? false;
        l['is_favourite'] = l['is_favourite'] ?? false;
        return l;
      }).toList();

      // ✅ Return full map (with is_purchased)
      return {
        "is_purchased": data["is_purchased"] ?? false,
        "laws": formattedLaws,
      };
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["message"] ?? "Failed to fetch laws. Status: ${response.statusCode}");
    }
  } catch (e) {
    throw Exception("Network error while fetching laws: $e");
  }
}

// -----------------------------------------------------------
// 🔹 CHECKOUT API (Updated - Stripe token removed)
// -----------------------------------------------------------
static Future<Map<String, dynamic>> submitCheckout({
  required String firstname,
  required String lastname,
  required String email,
  required String phone,
  required String city,
  required String state,
  required String zip,
  required String country,
  required String address,
  required String paymentType, // cod, stripe, paypal, etc.
  required String price,
  int? bookId,
}) async {
  final url = Uri.parse("$baseUrl/user/submit-checkout");
  final headers = await _getAuthHeaders();
  if (headers['Authorization'] == null) throw Exception('Authorization Error');

  final Map<String, dynamic> body = {
    "firstname": firstname,
    "lastname": lastname,
    "email": email,
    "phone": phone,
    "city": city,
    "state": state,
    "zip": zip,
    "country": country,
    "address": address,
    "payment_type": paymentType,
    "price": price,
    "book_id": bookId,
  };

  try {
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        "success": data["success"] ?? false,
        "message": data["message"] ?? "Checkout completed.",
        "order_no": data["order_no"] ?? "",
      };
    } else {
      return {
        "success": false,
        "message": data["message"] ?? "Checkout failed. Please try again.",
      };
    }
  } catch (e) {
    return {
      "success": false,
      "message": "Network error during checkout: $e",
    };
  }
}


// -----------------------------------------------------------
// 🔹 CREATE STRIPE PAYMENT INTENT (✅ Auth Enabled)
// -----------------------------------------------------------
static Future<String?> createStripePaymentIntent(String amount) async {
  try {
    final url = Uri.parse("https://ebook.hawkhorizon.com/api/create-payment-intent");

    // ✅ Get auth headers (same as checkout)
    final headers = await _getAuthHeaders();
    if (headers['Authorization'] == null) throw Exception('Authorization Error');

    // ✅ Add required headers
    headers["Content-Type"] = "application/json";
    headers["Accept"] = "application/json";

    // ✅ Always send numeric amount as number, not string
    final body = jsonEncode({"amount": amount});

    // ✅ Send request
    final response = await http.post(url, headers: headers, body: body);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final clientSecret = data["clientSecret"] ?? data["client_secret"];
      if (clientSecret == null) {
        debugPrint("❌ Missing clientSecret in response: $data");
        return null;
      }
      return clientSecret;
    } else {
      debugPrint("❌ PaymentIntent failed: ${response.statusCode} => ${response.body}");
      return null;
    }
  } catch (e) {
    debugPrint("❌ createStripePaymentIntent error: $e");
    return null;
  }
}

  // -----------------------------------------------------------
// 🔹 STRIPE PAYMENT API
// -----------------------------------------------------------
static Future<Map<String, dynamic>> submitStripePayment({
  required String stripeToken,
  required int bookId,
}) async {
  final url = Uri.parse("$baseUrl/user/stripe-payment");
  final headers = await _getAuthHeaders();

  if (headers['Authorization'] == null) throw Exception('Authorization Error');

  final Map<String, dynamic> body = {
    "payment_method": "stripe",
    "stripeToken": stripeToken,
    "book_id": bookId,
  };

  try {
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        "success": data["success"] ?? true,
        "message": data["message"] ?? "Payment successful!",
        "data": data,
      };
    } else {
      return {
        "success": false,
        "message": data["message"] ?? "Payment failed. Please try again.",
      };
    }
  } catch (e) {
    return {
      "success": false,
      "message": "Network error while processing payment: $e",
    };
  }
}


  // -----------------------------------------------------------
  // 🔹 GET SAVED BILLING DETAILS
  // -----------------------------------------------------------
  static Future<Map<String, dynamic>?> fetchBillingDetails() async {
    final url = Uri.parse("$baseUrl/user/checkout");
    final headers = await _getAuthHeaders();

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["billing"]; // this contains billing map
      }
    } catch (e) {
    print("Error fetching billing: $e");

    }
    return null;
  }

  // -----------------------------------------------------------
  // 🔹 FORGOT PASSWORD APIs
  // -----------------------------------------------------------

  // 1️⃣ SEND OTP TO EMAIL
  static Future<Map<String, dynamic>> sendForgotPasswordOtp(String email) async {
    final url = Uri.parse("$baseUrl/forget-password");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "OTP sent successfully to your email."
        };
      } else {
        return {"success": false, "message": data["message"] ?? "Failed to send OTP."};
      }
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // 2️⃣ VERIFY OTP AND GET TOKEN
  static Future<Map<String, dynamic>> verifyOtp(String otp) async {
    final url = Uri.parse("$baseUrl/otp-verification");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"otp": otp}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["token"] != null) {
        return {
          "success": true,
          "message": data["message"] ?? "OTP verified successfully.",
          "token": data["token"],
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Invalid or expired OTP."
        };
      }
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // 3️⃣ RESET PASSWORD USING TOKEN
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String password,
    required String confirmPassword,
  }) async {
    final url = Uri.parse("$baseUrl/reset-password");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "token": token,
          "password": password,
          "confirm_password": confirmPassword,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Password reset successfully!"
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Invalid or expired token."
        };
      }
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }


  }
