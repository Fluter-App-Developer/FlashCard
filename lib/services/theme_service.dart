import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors
  static const Color primaryGold = Color(0xffCEA52F);
  static const Color primaryAmber = Color(0xffCEA52F);
  static const Color primaryBlack = Colors.black;
  
  // Gradient Colors
  static const Color gradientStart = Color.fromARGB(255, 129, 99, 9);
  static const Color gradientMiddle = Color.fromARGB(255, 49, 38, 4);
  static const Color gradientEnd = Colors.black;
  
  // Card Colors
  static const Color cardBackground = Color(0xff1c1c1c);
  static const Color cardSecondary = Color(0xff2a2a2a);
  
  // Text Colors
  static const Color textPrimary = Color(0xffCEA52F);
  static const Color textSecondary = Colors.white70;
  static const Color textTertiary = Color.fromARGB(255, 184, 176, 176);
  
  // Favorite Colors
  static const Color favoriteActive = Colors.red;
  static const Color favoriteInactive = Color(0xffCEA52F);
  
  // Snackbar Colors
  static const Color snackbarBackground = Color(0xff1c1c1c);
  static const Color snackbarText = Colors.white;
  
  // Common Gradients
  static const RadialGradient backgroundGradient = RadialGradient(
    center: Alignment(0.0, -1.2),
    radius: 1.0,
    colors: [gradientStart, gradientMiddle, gradientEnd],
    stops: [0.0, 0.4, 1.0],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [cardBackground, cardSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient premiumCardGradient = LinearGradient(
    colors: [primaryBlack, Color.fromARGB(255, 55, 43, 5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
