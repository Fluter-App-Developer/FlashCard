// // lib/services/store_service.dart

// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/store_data_model.dart'; // Apne Model ka path confirm kar lein

// class StoreService {
//   // Base URL jo aapne Postman mein use kiya hai
//   static const String _baseUrl = "https://ebook.hawkhorizon.com/api"; 
//   static const String _storeEndpoint = "/user/store";
//   static const String _checkoutEndpoint = "/user/checkout";

//   // Dummy Token: Aapko is token ko asal mein 
//   // User Authentication ke baad secure tareeqe se store/fetch karna hoga.
//   String get _userToken {
//     // ⚠️ WARNING: Real app mein hardcode na karein!
//     // Example: Aap yahan shared_preferences ya flutter_secure_storage se token laa sakte hain.
//     return "YOUR_SECURE_AUTHENTICATION_TOKEN_HERE"; 
//   }

//   // 👉 1. GET Store Data API Call
//   Future<StoreData> fetchStoreData() async {
//     final url = Uri.parse(_baseUrl + _storeEndpoint);
    
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $_userToken', // Bearer Token zaroori hai
//         },
//       );

//       if (response.statusCode == 200) {
//         // Data successful mila
//         final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
//         return StoreData.fromJson(jsonResponse);
//       } else {
//         // API error (e.g., 401 Unauthorized, 404 Not Found)
//         throw Exception('Failed to load store data. Status: ${response.statusCode}');
//       }
//     } catch (e) {
//       // Network error (e.g., no internet connection)
//       throw Exception('Network error while fetching store data: $e');
//     }
//   }

//   // 👉 2. GET Checkout Details API Call (Optional, future ke liye)
//   Future<CheckoutData> fetchCheckoutDetails() async {
//     final url = Uri.parse(_baseUrl + _checkoutEndpoint);
    
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $_userToken', 
//         },
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
//         return CheckoutData.fromJson(jsonResponse);
//       } else {
//         throw Exception('Failed to load checkout details. Status: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error while fetching checkout details: $e');
//     }
//   }
// }