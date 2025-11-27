// 📄 lib/pages/laws_page.dart
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../controllers/language_provider.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/responsive_header.dart';
import 'checkout_screen.dart';

const Color _kGoldenColor = Color(0xffCEA52F);
const Color _kDarkCardColor = Color(0xFF1E1E1E);

class LawsPage extends StatefulWidget {
  final int bookId;
  const LawsPage({super.key, required this.bookId});

  @override
  State<LawsPage> createState() => _LawsPageState();
}

class _LawsPageState extends State<LawsPage> {
  List<Map<String, dynamic>> laws = [];
  List<Map<String, dynamic>> filteredLaws = [];
  bool isLoading = true;
  String? error;
  bool _isPurchased = false;
  String searchQuery = "";

  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    fetchLaws();
  }

  Future<void> fetchLaws() async {
    try {
      final response = await ApiService.fetchLawsByBookId(widget.bookId);
      if (response == null) throw Exception("No data received from API.");

      dynamic data = response;

      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (e) {
          throw Exception("Invalid JSON format from API.");
        }
      }

      if (data is! Map<String, dynamic>) {
        throw Exception("Invalid API response type: ${data.runtimeType}");
      }

      _isPurchased = data["is_purchased"] == true;
      final rawLaws = data["laws"];

      if (rawLaws is! List) {
        throw Exception("Invalid 'laws' data type: ${rawLaws.runtimeType}");
      }

      laws = rawLaws.map<Map<String, dynamic>>((e) {
        if (e is Map<String, dynamic>) return e;
        if (e is Map) return Map<String, dynamic>.from(e);
        return {};
      }).toList();

      for (var law in laws) {
        final lawId = law["id"]?.toString() ?? "";
        if (law["is_favourite"] == true) {
          _favoritesService.addFavorite(lawId);
        } else {
          _favoritesService.removeFavorite(lawId);
        }
        law["is_read"] = law["is_read"] ?? false;
      }

      filteredLaws = List.from(laws);
      setState(() => isLoading = false);
    } catch (e, s) {
      print("❌ Error in fetchLaws: $e");
      print(s);
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> toggleFavorite(int index) async {
    final law = filteredLaws[index];
    final lawId = law["id"];
    final lawIdStr = lawId.toString();
    final currentStatus = law["is_favourite"] == true;

    setState(() => filteredLaws[index]["is_favourite"] = !currentStatus);
    _favoritesService.toggleFavorite(lawIdStr);

    try {
      await ApiService.toggleLawFavorite(lawId);
    } catch (e) {
      setState(() => filteredLaws[index]["is_favourite"] = currentStatus);
      _favoritesService.toggleFavorite(lawIdStr);
    }
  }

  Future<void> markAsRead(int index) async {
    final law = filteredLaws[index];
    final lawId = law["id"];
    setState(() => filteredLaws[index]["is_read"] = true);
    try {
      await ApiService.markLawAsRead(lawId);
    } catch (e) {
      setState(() => filteredLaws[index]["is_read"] = false);
    }
  }

  void _filterLaws(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      filteredLaws = laws.where((law) {
        final title = (law["title"] ?? "").toString().toLowerCase();
        final content = (law["content"] ?? "").toString().toLowerCase();
        final id = (law["id"] ?? "").toString().toLowerCase();
        return title.contains(searchQuery) ||
            content.contains(searchQuery) ||
            id.contains(searchQuery);
      }).toList();
    });
  }

  // share now uses LanguageProvider to translate share content if needed
  Future<void> _shareLaw(Map<String, dynamic> law) async {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    try {
      final title = law["title"] ?? "Untitled Law";
      final content = law["content"] ?? "No content available.";
      String fullShareText;
      String subject;

      if (lang.isEnglish) {
        fullShareText = '📜 $title\n\n$content\n\n— from The 48 Laws App 📘';
        subject = 'Share this Law';
      } else {
        // translate title & content & footer
        final tTitle = await lang.translate(title);
        final tContent = await lang.translate(content);
        final tFooter = await lang.translate('— from The 48 Laws App 📘');
        fullShareText = '📜 $tTitle\n\n$tContent\n\n$tFooter';
        subject = await lang.translate('Share this Law');
      }

      await Share.share(fullShareText, subject: subject);
    } catch (e) {
      // show translated error message if possible
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      final errText = lang.isEnglish ? 'Error sharing: $e' : await lang.translate('Error sharing: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errText),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _buildUnlockCard(LanguageProvider lang) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CheckoutScreen(bookId: widget.bookId),
          ),
        );
        if (result == true) {
          await fetchLaws();
          final msg = lang.isEnglish
              ? "✅ All laws unlocked successfully!"
              : await lang.translate("✅ All laws unlocked successfully!");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0, top: 8.0),
        padding: const EdgeInsets.all(18.0),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_kGoldenColor, Color(0xff7a5f1f)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.45),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.lock_open_rounded, color: Colors.white, size: 34),
            const SizedBox(height: 10),
            // static label translated via ternary (fast)
            Text(
              lang.isEnglish ? "Unlock All Laws" : "Desbloquear las 48 leyes",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              lang.isEnglish ? "Tap to unlock" : "Toque para desbloquear",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLawCard(int index, LanguageProvider lang) {
    final law = filteredLaws[index];
    final isFav = law["is_favourite"] == true;
    final isRead = law["is_read"] == true;
    final lawId = law["id"]?.toString() ?? (index + 1).toString();

    return GestureDetector(
      onTap: () {
        markAsRead(index);
        _showLawPopup(law, index);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: _kDarkCardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.45),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // "Law X" label: use ternary (fast, no ML call)
                  Text(
                    lang.isEnglish ? "Law $lawId" : "Ley $lawId",
                    style: const TextStyle(
                      color: _kGoldenColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? _kGoldenColor : Colors.white54,
                          size: 20,
                        ),
                        onPressed: () => toggleFavorite(index),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.share_outlined,
                          color: Colors.white54,
                          size: 20,
                        ),
                        onPressed: () => _shareLaw(law),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Title - dynamic: use FutureBuilder to translate when needed
              FutureBuilder<String>(
                future: lang.isEnglish ? Future.value(law["title"] ?? "Untitled Law") : lang.translate(law["title"] ?? "Untitled Law"),
                builder: (context, snapshot) {
                  final text = snapshot.data ?? (law["title"] ?? "Untitled Law");
                  return Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
              const SizedBox(height: 8),
              // Content preview - dynamic translation as well
              FutureBuilder<String>(
                future: lang.isEnglish ? Future.value(law["content"] ?? "No content available.") : lang.translate(law["content"] ?? "No content available."),
                builder: (context, snapshot) {
                  final text = snapshot.data ?? (law["content"] ?? "No content available.");
                  return Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Icon(
                  Icons.menu_book_rounded,
                  color: isRead ? _kGoldenColor : Colors.transparent,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLawPopup(Map<String, dynamic> law, int index) {
    bool isFlipped = false;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void flipCard() => setStateDialog(() => isFlipped = !isFlipped);

            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Stack(
                children: [
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(color: Colors.black.withOpacity(0.5)),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                          border: Border.all(color: _kGoldenColor, width: 1.3),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: _kGoldenColor,
                          size: 20,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Center(
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 600),
                      tween: Tween(begin: 0.0, end: isFlipped ? 1.0 : 0.0),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        final angle = value * pi;
                        final isFrontVisible = value < 0.5;
                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          alignment: Alignment.center,
                          child: isFrontVisible
                              ? _popupFront(law, flipCard)
                              : Transform(
                                  transform: Matrix4.rotationY(pi),
                                  alignment: Alignment.center,
                                  child: _popupBack(law, flipCard),
                                ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _popupFront(Map<String, dynamic> law, VoidCallback flip) =>
      GestureDetector(
        onTap: flip,
        child: _popupCard(law["id"], law["title"], law["content"], false),
      );

 Widget _popupBack(Map<String, dynamic> law, VoidCallback flip) {
  final lang = Provider.of<LanguageProvider>(context, listen: false);

  return GestureDetector(
    onTap: flip,
    child: _popupCard(
      law["id"],
      lang.isEnglish
          ? "Law ${law["id"]} - Full Details"
          : "Ley ${law["id"]} - Detalles completos",
      law["full_detail"] ?? law["content"],
      true,
    ),
  );
}


  Widget _popupCard(id, title, content, bool scrollable) {
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    // Title Widget uses FutureBuilder when dynamic translation is needed
    Widget titleWidget() {
      if (lang.isEnglish) {
        return Text(
          title ?? "Untitled",
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        );
      } else {
        // If the title is already constructed as "Ley X - Detalles completos" in caller, skip extra translate
        // But to be safe we translate anyway if it looks like english text
        return FutureBuilder<String>(
          future: lang.translate(title ?? "Untitled"),
          builder: (context, snapshot) {
            final t = snapshot.data ?? (title ?? "Untitled");
            return Text(
              t,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            );
          },
        );
      }
    }

    // Content widget: translate if needed
    Widget contentWidget() {
      if (scrollable) {
        if (lang.isEnglish) {
          return SingleChildScrollView(
            child: Text(
              content ?? "No content available.",
              style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.7),
            ),
          );
        } else {
          return SingleChildScrollView(
            child: FutureBuilder<String>(
              future: lang.translate(content ?? "No content available."),
              builder: (context, snapshot) {
                final t = snapshot.data ?? (content ?? "No content available.");
                return Text(
                  t,
                  style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.7),
                );
              },
            ),
          );
        }
      } else {
        if (lang.isEnglish) {
          return Text(
            content ?? "No content available.",
            style: const TextStyle(color: Colors.white70, fontSize: 16, fontStyle: FontStyle.italic),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          );
        } else {
          return FutureBuilder<String>(
            future: lang.translate(content ?? "No content available."),
            builder: (context, snapshot) {
              final t = snapshot.data ?? (content ?? "No content available.");
              return Text(
                t,
                style: const TextStyle(color: Colors.white70, fontSize: 16, fontStyle: FontStyle.italic),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              );
            },
          );
        }
      }
    }

    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: 420,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff2B2B2B), Color(0xff1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _kGoldenColor, width: 2.5),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _kGoldenColor.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.7),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: scrollable
          ? contentWidget()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget(),
                const SizedBox(height: 16),
                contentWidget(),
                const Spacer(),
                Center(
                  child: Icon(
                    Icons.flip,
                    color: _kGoldenColor.withOpacity(0.7),
                    size: 30,
                  ),
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, lang, _) {
        return Scaffold(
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
                children: [
                  // 🔹 Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: _kGoldenColor,
                            size: 20, // ✅ perfect small size
                          ),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const Expanded(
                          child: Center(child: ResponsiveHeader()),
                        ),
                        const SizedBox(width: 48), // Right spacing same as back
                      ],
                    ),
                  ),

                  // 🔹 Search (we build hint text asynchronously only when needed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: lang.isEnglish
                        ? TextField(
                            onChanged: _filterLaws,
                            decoration: InputDecoration(
                              hintText: "Search by title, ID, or content...",
                              hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                              prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 20),
                              filled: true,
                              fillColor: _kDarkCardColor.withOpacity(0.7),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.0),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          )
                        : FutureBuilder<String>(
                            future: lang.translate("Search by title, ID, or content..."),
                            builder: (context, snapshot) {
                              final hint = snapshot.data ?? "Buscar leyes...";
                              return TextField(
                                onChanged: _filterLaws,
                                decoration: InputDecoration(
                                  hintText: hint,
                                  hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                                  prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 20),
                                  filled: true,
                                  fillColor: _kDarkCardColor.withOpacity(0.7),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16.0),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 16),

                  // 🔹 Laws List
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: _kGoldenColor,
                              ),
                            )
                          : error != null
                              ? FutureBuilder<String>(
                                  future: lang.isEnglish ? Future.value(error!) : lang.translate(error!),
                                  builder: (context, snapshot) {
                                    final err = snapshot.data ?? error!;
                                    return Center(
                                      child: Text(
                                        err,
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 16,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    );
                                  },
                                )
                              : filteredLaws.isEmpty
                                  ? FutureBuilder<String>(
                                      future: lang.isEnglish ? Future.value("No laws found for this book.") : lang.translate("No laws found for this book."),
                                      builder: (context, snapshot) {
                                        final txt = snapshot.data ?? "No laws found for this book.";
                                        return Center(
                                          child: Text(
                                            txt,
                                            style: const TextStyle(color: Colors.white70),
                                          ),
                                        );
                                      },
                                    )
                                  : ListView.builder(
                                      physics: const BouncingScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      itemCount: _isPurchased ? filteredLaws.length : filteredLaws.length + 1,
                                      itemBuilder: (context, index) {
                                        if (!_isPurchased && index == filteredLaws.length) {
                                          return _buildUnlockCard(lang);
                                        }
                                        return _buildLawCard(index, lang);
                                      },
                                    ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
