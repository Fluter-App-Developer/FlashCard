import 'dart:convert';

import 'package:ebook_app/auth/pages/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ebook_app/services/api_service.dart';
import 'package:ebook_app/bottombar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthController {
  // 🔹 SIGN UP METHOD (Robust + Debuggable)
  static Future<bool> register({
    required BuildContext context,
    required String name,
    required String email,
    required String phone,
    required String password,
    required bool termsAccepted,
  }) async {
    if (!termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please accept terms and conditions to sign up."),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }

    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xffCEA52F)),
      ),
    );

    dynamic resultRaw;
    Map<String, dynamic>? result;

    try {
      // Call API
      resultRaw = await ApiService.registerUser(
        name: name,
        email: email,
        phone: phone,
        password: password,
        termsAccepted: termsAccepted,
      );

      // DEBUG: Always print raw result so we can see server response
      print("DEBUG: register() raw result → ${resultRaw.runtimeType}: $resultRaw");

      // Normalize result to Map<String, dynamic>
      if (resultRaw == null) {
        // Null result from ApiService
        result = {
          "success": false,
          "message": "No response from server.",
        };
      } else if (resultRaw is Map<String, dynamic>) {
        result = resultRaw;
      } else if (resultRaw is String) {
        // Sometimes API service returns JSON string
        try {
          final parsed = jsonDecode(resultRaw);
          if (parsed is Map<String, dynamic>) {
            result = parsed;
          } else {
            result = {"success": false, "message": parsed.toString()};
          }
        } catch (e) {
          result = {"success": false, "message": "Invalid JSON string response"};
        }
      } else {
        // If ApiService returned http.Response or other object, try to handle common cases
        try {
          final candidate = resultRaw.toString();
          final parsed = jsonDecode(candidate);
          if (parsed is Map<String, dynamic>) {
            result = parsed;
          } else {
            result = {"success": false, "message": candidate};
          }
        } catch (e) {
          result = {"success": false, "message": resultRaw.toString()};
        }
      }

      print("DEBUG: register() normalized result → $result");

      final success = result["success"] == true;
      final token = result["token"];
      final message = (result["message"] ?? "Action finished.").toString();

      // SUCCESS
      if (success && token != null && token.toString().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("auth_token", token.toString());
        await prefs.setBool("isLoggedIn", true);

        // close loading safely
        if (Navigator.canPop(context)) Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.green),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 0)),
          (Route<dynamic> route) => false,
        );

        return true;
      }

      // ERROR CASE
      // close loading safely
      if (Navigator.canPop(context)) Navigator.pop(context);

      // If Laravel style validation errors exist, extract them
      if (result.containsKey("errors") && result["errors"] != null) {
        final errorsRaw = result["errors"];
        String errorMessage = "Please check your entered details.";

        try {
          if (errorsRaw is Map) {
            final errors = Map<String, dynamic>.from(errorsRaw);
            // Prefer email -> phone -> first available
            if (errors.containsKey("email") && errors["email"] is List && errors["email"].isNotEmpty) {
              errorMessage = errors["email"][0].toString();
            } else if (errors.containsKey("phone") && errors["phone"] is List && errors["phone"].isNotEmpty) {
              errorMessage = errors["phone"][0].toString();
            } else if (errors.isNotEmpty) {
              final firstKey = errors.keys.first;
              final firstVal = errors[firstKey];
              if (firstVal is List && firstVal.isNotEmpty) {
                errorMessage = firstVal[0].toString();
              } else {
                errorMessage = firstVal.toString();
              }
            }
          } else if (errorsRaw is List && errorsRaw.isNotEmpty) {
            errorMessage = errorsRaw[0].toString();
          } else {
            errorMessage = errorsRaw.toString();
          }
        } catch (e) {
          print("DEBUG: error parsing errors map -> $e");
          errorMessage = result["message"]?.toString() ?? "Validation failed.";
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.redAccent),
        );

        return false;
      }

      // If message exists and is not the generic "Validation Error!", show it
      final serverMessage = result["message"]?.toString();
      if (serverMessage != null && serverMessage.isNotEmpty && serverMessage != "Validation Error!") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(serverMessage), backgroundColor: Colors.redAccent),
        );
        return false;
      }

      // If we reach here, we don't have a useful message — show detailed fallback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Something went wrong. See console for details."),
          backgroundColor: Colors.redAccent,
        ),
      );

      return false;
    } catch (e, st) {
      // Ensure loading closed
      if (Navigator.canPop(context)) Navigator.pop(context);

      // Print full error + stack for debugging
      print("ERROR: register() exception -> $e\n$st");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Network or parsing error: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }
  }

  // 🔹 LOGIN METHOD (unchanged but safer)
  static Future<bool> login({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xffCEA52F)),
      ),
    );

    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      print("🔹 Generated FCM Token: $fcmToken");

      final resultRaw = await ApiService.loginUser(
        email: email,
        password: password,
        fcmToken: fcmToken,
      );

      print("DEBUG: login raw result -> ${resultRaw.runtimeType}: $resultRaw");

      Map<String, dynamic> result;
      if (resultRaw == null) {
        result = {"success": false, "message": "No response from server."};
      } else if (resultRaw is Map<String, dynamic>) {
        result = resultRaw;
      } else {
        try {
          result = Map<String, dynamic>.from(jsonDecode(resultRaw.toString()));
        } catch (_) {
          result = {"success": false, "message": resultRaw.toString()};
        }
      }

      final success = result["success"] == true;
      final token = result["token"];
      final message = (result["message"] ?? "Action finished.").toString();

      if (Navigator.canPop(context)) Navigator.pop(context);

      if (success && token != null && token.toString().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("auth_token", token.toString());
        await prefs.setBool("isLoggedIn", true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.green),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 0)),
          (Route<dynamic> route) => false,
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
        return false;
      }
    } catch (e, st) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      print("ERROR: login exception -> $e\n$st");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong: $e"), backgroundColor: Colors.redAccent),
      );
      return false;
    }
  }

  // 🚀 LOGOUT METHOD
  static Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("auth_token");
    await prefs.remove("isLoggedIn");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("You have been logged out successfully!"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("auth_token");
  }
}
