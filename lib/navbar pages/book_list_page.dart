import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/language_provider.dart';
import '../services/api_service.dart';
import 'lawspage.dart';
import '../widgets/responsive_header.dart';

// 🎨 Theme colors
const Color _kGoldenColor = Color(0xffCEA52F);
const Color _kDarkCardColor = Color(0xff1c1c1c);

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  List<Map<String, dynamic>> books = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  Future<void> fetchBooks() async {
    try {
      final data = await ApiService.fetchBooks();

      if (data == null || data.isEmpty) {
        books = [
          {
            "id": 1,
            "title": "The 48 Laws of Divine Power",
            "author": "Dr. UMAR",
            "laws_count": 48,
          },
          {
            "id": 2,
            "title": "Divine Leadership Principles",
            "author": "Dr. UMAR",
            "laws_count": 12,
          },
          {
            "id": 3,
            "title": "Understanding Spiritual Law",
            "author": "Dr. UMAR",
            "laws_count": 24,
          },
        ];
      } else {
        books = data;
      }

      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, -1.2),
              radius: 1.0,
              colors: [
                Color.fromARGB(255, 129, 99, 9),
                Color.fromARGB(255, 49, 38, 4),
                Colors.black,
              ],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 🔝 Header
                Padding(
                  padding: EdgeInsets.only(
                    top: isTablet ? 40 : 30,
                    left: isTablet ? 40 : 20,
                    right: isTablet ? 40 : 20,
                  ),
                  child: const ResponsiveHeader(),
                ),
                const SizedBox(height: 10),

                // 🏷️ Centered & Stylish heading
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 40 : 20, vertical: 8),
                  child: Center(
                    child: FutureBuilder<String>(
                      future: languageProvider.translate("MY E-BOOKS"),
                      builder: (_, snap) => Text(
                        snap.data ?? "MY E-BOOKS",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _kGoldenColor,
                          fontSize: isTablet ? 30 : 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.6),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 📚 Book List
                Expanded(
                  child: isLoading
                      ? const Center(
                          child:
                              CircularProgressIndicator(color: _kGoldenColor),
                        )
                      : error != null
                          ? Center(
                              child: FutureBuilder<String>(
                                future: languageProvider.translate(
                                    "Error loading books."),
                                builder: (_, snap) => Text(
                                  snap.data ?? "Error loading books.",
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : books.isEmpty
                              ? Center(
                                  child: FutureBuilder<String>(
                                    future: languageProvider.translate(
                                        "No books found."),
                                    builder: (_, snap) => Text(
                                      snap.data ?? "No books found.",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: books.length,
                                  itemBuilder: (context, index) {
                                    final book = books[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                LawsPage(bookId: book["id"]),
                                          ),
                                        );
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        margin:
                                            const EdgeInsets.only(bottom: 18),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xff2a2a2a),
                                              Color(0xff1b1b1b),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          border: Border.all(
                                            color: _kGoldenColor
                                                .withOpacity(0.4),
                                            width: 1.3,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.5),
                                              blurRadius: 12,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              // 🟡 Book Icon
                                              Container(
                                                height: 58,
                                                width: 58,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient:
                                                      const LinearGradient(
                                                    colors: [
                                                      Color(0xffd4af37),
                                                      Color(0xffb8860b),
                                                    ],
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: _kGoldenColor
                                                          .withOpacity(0.4),
                                                      blurRadius: 10,
                                                      offset:
                                                          const Offset(0, 3),
                                                    ),
                                                  ],
                                                ),
                                                child: const Icon(
                                                  Icons.menu_book_rounded,
                                                  color: Colors.white,
                                                  size: 28,
                                                ),
                                              ),
                                              const SizedBox(width: 16),

                                              // 📖 Book Details
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    FutureBuilder<String>(
                                                      future: languageProvider.translate(
                                                          book["title"] ??
                                                              "Untitled Book"),
                                                      builder: (_, snap) => Text(
                                                        snap.data ??
                                                            "Untitled Book",
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 17,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    FutureBuilder<String>(
                                                      future: languageProvider.translate(
                                                          "By ${book["author"] ?? "Unknown"}"),
                                                      builder: (_, snap) => Text(
                                                        snap.data ??
                                                            "By ${book["author"] ?? "Unknown"}",
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 5),
                                                    FutureBuilder<String>(
                                                      future: languageProvider.translate(
                                                          "${book["laws_count"] ?? '0'} Laws"),
                                                      builder: (_, snap) => Text(
                                                        snap.data ??
                                                            "${book["laws_count"] ?? '0'} Laws",
                                                        style: TextStyle(
                                                          color: _kGoldenColor
                                                              .withOpacity(0.9),
                                                          fontSize: 12.5,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // ➡️ Arrow icon
                                              const Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                color: Colors.white70,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
