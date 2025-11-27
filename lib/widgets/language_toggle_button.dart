import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/language_provider.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.language, color: Colors.white),
        const SizedBox(width: 6),
        Switch(
          value: !languageProvider.isEnglish,
          activeColor: Colors.amber,
          onChanged: (_) {
            languageProvider.toggleLanguage();
          },
        ),
        Text(
          languageProvider.isEnglish ? 'EN' : 'ES',
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
