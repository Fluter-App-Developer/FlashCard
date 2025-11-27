import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ebook_app/widgets/animated_settings_icon.dart';
import '../controllers/language_provider.dart';

class ResponsiveHeader extends StatelessWidget {
  const ResponsiveHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: screenWidth < 600 ? 16 : 20,
        horizontal: screenWidth < 600 ? 12 : 24,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🔹 Left: Logo
          Image.asset(
            "assets/images/ebooklogo.png",
            height: screenWidth < 600 ? 48 : 64,
            width: screenWidth < 600 ? 48 : 64,
            fit: BoxFit.contain,
          ),

          // 🔹 Center: Fixed two-line title
          Expanded(
            child: FutureBuilder<List<String>>(
              future: Future.wait([
                languageProvider.translate("THE 48 LAWS OF"),
                languageProvider.translate("DIVINE POWER"),
              ]),
              builder: (context, snapshot) {
                final texts = snapshot.data ?? ["THE 48 LAWS OF", "DIVINE POWER"];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth < 600 ? 6 : 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        texts[0].toUpperCase(),
                        textAlign: TextAlign.center,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'serif',
                          letterSpacing: screenWidth < 600 ? 1.8 : 2.4,
                          fontSize: screenWidth < 600 ? 16 : 20,
                          color: const Color(0xffCEA52F),
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        texts[1].toUpperCase(),
                        textAlign: TextAlign.center,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'serif',
                          letterSpacing: screenWidth < 600 ? 1.8 : 2.4,
                          fontSize: screenWidth < 600 ? 16 : 20,
                          color: const Color(0xffCEA52F),
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // 🔹 Right: Settings icon
          AnimatedSettingsIcon(
            color: const Color(0xffCEA52F),
            size: screenWidth < 600 ? 28 : 34,
          ),
        ],
      ),
    );
  }
}
