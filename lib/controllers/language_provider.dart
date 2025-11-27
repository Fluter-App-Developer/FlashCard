import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/translation_service.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'en'; // default English
  final TranslationService _translator = TranslationService();

  // 🔹 Optional cache to prevent re-translating same text repeatedly
  final Map<String, String> _translationCache = {};

  LanguageProvider() {
    _loadLanguagePreference();
  }

  String get currentLanguage => _currentLanguage;
  bool get isEnglish => _currentLanguage == 'en';

  // 🔹 Toggle language (English ↔ Spanish)
  Future<void> toggleLanguage() async {
    _currentLanguage = _currentLanguage == 'en' ? 'es' : 'en';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _currentLanguage);
    _translationCache.clear(); // clear cache on language switch
  }

  // 🔹 Set a specific language manually
  Future<void> setLanguage(String lang) async {
    _currentLanguage = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _currentLanguage);
    _translationCache.clear();
  }

  // 🔹 Load saved language from SharedPreferences
  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language') ?? 'en';
    notifyListeners();
  }

  // 🔹 Translate text dynamically using MLKit (with cache)
  Future<String> translate(String text) async {
    if (text.trim().isEmpty) return text; // ignore empty strings
    if (_currentLanguage == 'en') return text;

    // check cache
    final cacheKey = '$_currentLanguage::$text';
    if (_translationCache.containsKey(cacheKey)) {
      return _translationCache[cacheKey]!;
    }

    // perform translation
    final translated =
        await _translator.translateText(text, 'en', _currentLanguage);

    // save to cache
    _translationCache[cacheKey] = translated;
    return translated;
  }
}
