import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart'; // for kReleaseMode & kIsWeb
import 'package:flutter_localizations/flutter_localizations.dart';

// ✅ Stripe import
import 'package:flutter_stripe/flutter_stripe.dart';

// ✅ Firebase imports
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// ✅ App imports
import 'package:ebook_app/pages/onboard.dart';
import 'package:ebook_app/services/favorites_service.dart';
import 'package:ebook_app/controllers/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Firebase initialize first
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Global Flutter error handler (release me silent crash avoid)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint("🔥 Flutter error: ${details.exceptionAsString()}");
  };

  // ✅ Stripe initialize only on mobile (safe version)
  if (!kIsWeb) {
    try {
      Stripe.publishableKey =
          'pk_live_51Irp9wJPSAVVe9kpgShzeYg2ORZAjtnajQKAZc6iqBaONTNPsJXu50e9xTmrC92w6yW1NWBFqbopDfRa1l04Sv00000WooBhnq';

      // ⚠️ merchantIdentifier sirf iOS ke liye hota hai (Android me hatao)
      await Stripe.instance.applySettings();

      debugPrint("✅ Stripe initialized successfully");
    } catch (e) {
      debugPrint("❌ Stripe initialization failed: $e");
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesService()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, _) {
          return MaterialApp(
            title: 'Ebook App',
            debugShowCheckedModeBanner: false,

            // ✅ Theme
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            ),

            // ✅ Home
            home: const Onboard(),

            // ✅ Localization
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('es'),
            ],
            localeResolutionCallback: (locale, supportedLocales) {
              return Locale(languageProvider.currentLanguage);
            },
          );
        },
      ),
    );
  }
}
