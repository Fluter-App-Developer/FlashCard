import 'package:ebook_app/navbar%20pages/book_list_page.dart';
import 'package:ebook_app/navbar%20pages/homepage.dart';
import 'package:ebook_app/navbar%20pages/profilepage.dart';
import 'package:ebook_app/navbar%20pages/storepage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/language_provider.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;
  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // ❌ Removed const because pages will rebuild on language change
  late final List<Widget> _pages = [
    Homepage2(),
    BookListScreen(),
    Storepage(),
    Profilepage(),
  ];

  void _showLanguageSelector() {
    final languageProvider = context.read<LanguageProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FutureBuilder<String>(
                future: languageProvider.translate("Select Language"),
                builder: (context, snapshot) {
                  return Text(
                    snapshot.data ?? "Select Language",
                    style: const TextStyle(
                      color: Color(0xffCEA52F),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Text("🇺🇸", style: TextStyle(fontSize: 22)),
                title: FutureBuilder<String>(
                  future: languageProvider.translate("English"),
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data ?? "English",
                      style: const TextStyle(color: Colors.white),
                    );
                  },
                ),
                onTap: () async {
                  await languageProvider.setLanguage('en');
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        await languageProvider.translate(
                          "Language set to English",
                        ),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Text("🇪🇸", style: TextStyle(fontSize: 22)),
                title: FutureBuilder<String>(
                  future: languageProvider.translate("Spanish"),
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data ?? "Spanish",
                      style: const TextStyle(color: Colors.white),
                    );
                  },
                ),
                onTap: () async {
                  await languageProvider.setLanguage('es');
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        await languageProvider.translate(
                          "Language set to Spanish",
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        return Scaffold(
          body: _currentIndex < 4 ? _pages[_currentIndex] : _pages[0],
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 56, 48, 20), Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: BottomNavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xffCEA52F),
              unselectedItemColor: Colors.white70,
              currentIndex: _currentIndex,
              onTap: (index) {
                if (index == 4) {
                  _showLanguageSelector();
                } else {
                  setState(() {
                    _currentIndex = index;
                  });
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  label: languageProvider.isEnglish ? "Home" : "Inicio",
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.menu_book_outlined),
                  label: languageProvider.isEnglish ? "My Books" : "Mis Libros",
                ),

                BottomNavigationBarItem(
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: languageProvider.isEnglish ? "Store" : "Tienda",
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  label: languageProvider.isEnglish ? "Profile" : "Perfil",
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.language_outlined),
                  label: languageProvider.isEnglish ? "Language" : "Idioma",
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
