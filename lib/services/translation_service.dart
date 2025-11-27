import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  // Caches downloaded models for offline use
  final Map<String, OnDeviceTranslator> _translators = {};

  Future<String> translateText(String text, String from, String to) async {
    if (text.trim().isEmpty) return text;

    try {
      // Unique key for translator pair
      final key = '$from-$to';

      // Use cached translator or create a new one
      var translator = _translators[key];
      translator ??= OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.values
            .firstWhere((lang) => lang.bcpCode == from),
        targetLanguage: TranslateLanguage.values
            .firstWhere((lang) => lang.bcpCode == to),
      );

      _translators[key] = translator;

      // Ensure model is downloaded
      final modelManager = OnDeviceTranslatorModelManager();
      if (!await modelManager.isModelDownloaded(to)) {
        await modelManager.downloadModel(to);
      }

      // Perform translation
      final translated = await translator.translateText(text);
      return translated;
    } catch (e) {
      print("Translation error: $e");
      return text; // fallback to original text
    }
  }

  // Optional: clear models from cache
  Future<void> dispose() async {
    for (var t in _translators.values) {
      t.close();
    }
    _translators.clear();
  }
}
