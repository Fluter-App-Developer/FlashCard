import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HomeService {
  final storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>?> fetchHomeData() async {
    try {
      final token = await storage.read(key: "auth_token");

      final response = await http.get(
        Uri.parse("https://ebook.hawkhorizon.com/api/user/home"),
        headers: {
          // Token should be correctly read and present here
          "Authorization": "Bearer $token", 
          "Accept": "application/json",
        },
      );

      print("Home API Status: ${response.statusCode}");
      print("Home API Raw Response: ${response.body}");

      if (response.statusCode == 200) {
        if (response.body.isEmpty) return null;
        
        final decodedBody = jsonDecode(response.body);
        
        // Ensure the decoded data is a map
        if (decodedBody is Map<String, dynamic>) {
            return decodedBody;
        }
        return null;
        
      } else {
        // For non-200 status codes (e.g., 401 Unauthorized)
        return null; 
      }
    } catch (e) {
      print("Exception in fetchHomeData: $e");
      return null;
    }
  }
}