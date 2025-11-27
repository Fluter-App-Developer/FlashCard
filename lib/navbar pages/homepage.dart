import 'package:ebook_app/bottombar.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:ebook_app/widgets/animated_favorite_icon.dart';
import 'package:ebook_app/widgets/responsive_header.dart';
import 'package:ebook_app/services/favorites_service.dart';
import 'package:ebook_app/controllers/home_controller.dart';
import 'package:ebook_app/models/home_model.dart';
import '../controllers/language_provider.dart';
import 'package:share_plus/share_plus.dart';

const Color _kGolden = Color(0xFFDAA520);
const Color _kDark = Color(0xFF0D0D0D);

class Homepage2 extends StatelessWidget {
  const Homepage2({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeController>(
      create: (_) => HomeController(),
      child: const _HomePageView(),
    );
  }
}

class _HomePageView extends StatefulWidget {
  const _HomePageView();

  @override
  State<_HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<_HomePageView> {
  void _showLawReadMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFFDAA520),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLawPopup(String lawTitle, String lawContent) {
    showDialog(
      context: context,
      builder: (context) => _LawPopupCard(lawTitle: lawTitle, lawContent: lawContent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final languageProvider = context.watch<LanguageProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isSmallScreen = screenWidth < 360;

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFDAA520)));
    }

    if (controller.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Error: ${controller.errorMessage}", style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: controller.fetchHomeData,
              icon: const Icon(Icons.refresh, color: Colors.black),
              label: const Text("Retry", style: TextStyle(color: Colors.black)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDAA520)),
            ),
          ],
        ),
      );
    }

    final homeData = controller.homeData;
    final lawOfTheDay = homeData?.lawOfTheDay;
    if (homeData == null || lawOfTheDay == null) {
      return const Center(child: Text("No data available.", style: TextStyle(color: Colors.white)));
    }

    final favoritesService = controller.favoritesService;

    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, -1.2),
              radius: 1.0,
              colors: [Color.fromARGB(255, 129, 99, 9), Color.fromARGB(255, 49, 38, 4), Colors.black],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: isTablet ? 35 : 28, left: isTablet ? 40 : 20, right: isTablet ? 40 : 20),
                  child: const Align(alignment: Alignment.center, child: ResponsiveHeader()),
                ),
                SizedBox(height: isTablet ? 15 : 10),
                
                if (!homeData.isPurchased)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 20),
                    child: Container(
                      height: isTablet ? 195 : (isSmallScreen ? 140 : 160),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(width: 2, color: const Color(0xFFDAA520)),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A1A1A), Color(0xFF2D2000), Color(0xFF1A1A1A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.0, 0.5, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFFDAA520).withOpacity(0.3), blurRadius: 20, spreadRadius: 2),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 30 : (isSmallScreen ? 16 : 22),
                          vertical: isTablet ? 24 : (isSmallScreen ? 16 : 20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(isTablet ? 14 : 10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFDAA520), Color(0xFFFFA500)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [BoxShadow(color: const Color(0xFFDAA520).withOpacity(0.4), blurRadius: 12, spreadRadius: 2)],
                              ),
                              child: Icon(FontAwesomeIcons.crown, color: const Color(0xFF0D0D0D), size: isTablet ? 28 : (isSmallScreen ? 20 : 24)),
                            ),
                            SizedBox(width: isTablet ? 18 : 14),
                            
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    languageProvider.isEnglish ? "Unlock All 48 Laws" : "Desbloquear las 48 leyes",
                                    style: TextStyle(
                                      color: const Color(0xFFDAA520),
                                      fontWeight: FontWeight.w900,
                                      fontSize: isTablet ? 20 : (isSmallScreen ? 14 : 16),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    languageProvider.isEnglish ? "Get Premium Access" : "Acceso Premium",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: isTablet ? 15 : (isSmallScreen ? 11 : 13),
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 14 : 10, vertical: isTablet ? 6 : 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDAA520).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFDAA520).withOpacity(0.3), width: 1),
                                  ),
                                  child: Text(
                                    "\$2.99",
                                    style: TextStyle(
                                      color: const Color(0xFFDAA520),
                                      fontSize: isTablet ? 20 : (isSmallScreen ? 16 : 18),
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 12 : 10),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 2)),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDAA520),
                                    foregroundColor: const Color(0xFF0D0D0D),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 22 : (isSmallScreen ? 14 : 18),
                                      vertical: isTablet ? 14 : (isSmallScreen ? 10 : 12),
                                    ),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    elevation: 8,
                                    shadowColor: const Color(0xFFDAA520).withOpacity(0.5),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.lock_open_rounded, color: const Color(0xFF0D0D0D), size: isTablet ? 20 : (isSmallScreen ? 14 : 16)),
                                      SizedBox(width: isTablet ? 8 : 6),
                                      Text(
                                        languageProvider.isEnglish ? "Buy Now" : "Comprar",
                                        style: TextStyle(
                                          color: const Color(0xFF0D0D0D),
                                          fontWeight: FontWeight.w900,
                                          fontSize: isTablet ? 16 : (isSmallScreen ? 12 : 14),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: isTablet ? 35 : 25),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 20),
                  child: Row(
                    children: [
                      Expanded(child: _buildDashboard(context: context, icon: favoritesService.isFavorite(lawOfTheDay.id.toString()) ? Icons.favorite : Icons.favorite_outline, value: "${homeData.userFavouritesCount}", name: languageProvider.isEnglish ? "Favourites" : "Favoritos")),
                      SizedBox(width: isTablet ? 15 : 10),
                      Expanded(child: _buildDashboard(context: context, icon: Icons.done_all_outlined, value: "${homeData.userReadsCount}", name: languageProvider.isEnglish ? "Completed" : "Completado")),
                      SizedBox(width: isTablet ? 15 : 10),
                      Expanded(child: _buildDashboard(context: context, icon: Icons.lock_clock_outlined, value: "${homeData.userRemainingCount}", name: languageProvider.isEnglish ? "Remaining" : "Restante")),
                    ],
                  ),
                ),
                SizedBox(height: isTablet ? 35 : 25),
                
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 20, vertical: isTablet ? 10 : 6),
                  child: Center(
                    child: FutureBuilder<String>(
                      future: languageProvider.translate("Law of the Day"),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? "Law of the Day",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFFDAA520),
                            fontWeight: FontWeight.w700,
                            fontSize: isTablet ? 22 : 18,
                            letterSpacing: 0.6,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 20),
                  child: GestureDetector(
                    onTap: () => _showLawPopup(lawOfTheDay.name, lawOfTheDay.content),
                    child: Container(
                      height: isTablet ? 400 : (isSmallScreen ? 320 : 350),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Colors.black, Color.fromARGB(255, 55, 43, 5)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        border: Border.all(color: const Color(0xFFDAA520)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : (isSmallScreen ? 20 : 30), vertical: isTablet ? 35 : 30),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                "${languageProvider.isEnglish ? "Law" : "Ley"} ${lawOfTheDay.id}",
                                style: TextStyle(color: const Color(0xFFDAA520), fontWeight: FontWeight.bold, fontSize: isTablet ? 24 : (isSmallScreen ? 18 : 20)),
                              ),
                              const Spacer(),
                              AnimatedFavoriteIcon(
                                lawId: lawOfTheDay.id.toString(),
                                lawTitle: lawOfTheDay.name,
                                size: isTablet ? 28 : 24,
                                onTap: () => controller.toggleLawFavorite(lawOfTheDay.id, lawOfTheDay.name),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await Share.share('📜 ${lawOfTheDay.name}\n\n${lawOfTheDay.content}\n\n— from The 48 Laws App 📘', subject: 'Share Law of the Day');
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error sharing: $e'), backgroundColor: Colors.redAccent));
                                  }
                                },
                                icon: const Icon(Icons.share_outlined),
                                color: const Color.fromARGB(255, 164, 160, 160),
                                iconSize: isTablet ? 28 : 24,
                              ),
                            ],
                          ),
                          SizedBox(height: isTablet ? 35 : (isSmallScreen ? 20 : 30)),
                          FutureBuilder<String>(
                            future: languageProvider.translate(lawOfTheDay.name),
                            builder: (context, snapshot) {
                              return Text(
                                snapshot.data ?? lawOfTheDay.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: const Color(0xFFDAA520), fontWeight: FontWeight.bold, fontSize: isTablet ? 20 : (isSmallScreen ? 15 : 17)),
                              );
                            },
                          ),
                          SizedBox(height: isTablet ? 25 : 20),
                          Expanded(
                            child: SingleChildScrollView(
                              child: FutureBuilder<String>(
                                future: languageProvider.translate(lawOfTheDay.content),
                                builder: (context, snapshot) {
                                  return Text(
                                    snapshot.data ?? lawOfTheDay.content,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: const Color.fromARGB(255, 184, 176, 176), fontStyle: FontStyle.italic, fontSize: isTablet ? 19 : (isSmallScreen ? 15 : 17), height: 1.4),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: isTablet ? 10 : 8),
                          Text("-2 Corinthians 12:9", style: TextStyle(color: const Color.fromARGB(255, 184, 176, 176), fontSize: isTablet ? 15 : (isSmallScreen ? 11 : 13))),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(isTablet ? 40 : 20, isTablet ? 25 : 20, isTablet ? 40 : 20, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await controller.markLawAsRead(lawOfTheDay.id);
                        _showLawReadMessage("Law ${lawOfTheDay.id} marked as read!");
                      },
                      icon: const Icon(Icons.check_circle_outline, color: Colors.black),
                      label: Text(languageProvider.isEnglish ? "Mark as Read" : "Marcar como leído", style: const TextStyle(color: Colors.black)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDAA520),
                        padding: EdgeInsets.symmetric(vertical: isTablet ? 15 : 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isTablet ? 70 : 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard({required BuildContext context, required IconData icon, required String value, required String name}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isSmallScreen = screenWidth < 360;

    return Container(
      height: isTablet ? 120 : (isSmallScreen ? 80 : 100),
      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDAA520)), borderRadius: BorderRadius.circular(20), color: Colors.black),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 10 : (isSmallScreen ? 5 : 7), horizontal: isTablet ? 15 : (isSmallScreen ? 8 : 10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFDAA520), size: isTablet ? 24 : (isSmallScreen ? 16 : 20)),
            SizedBox(height: isTablet ? 4 : 2),
            Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isTablet ? 24 : (isSmallScreen ? 16 : 20))),
            SizedBox(height: isTablet ? 4 : 2),
            Flexible(child: Text(name, textAlign: TextAlign.center, style: TextStyle(color: const Color.fromARGB(255, 139, 136, 136), fontSize: isTablet ? 14 : (isSmallScreen ? 10 : 12)))),
          ],
        ),
      ),
    );
  }
}

class _LawPopupCard extends StatelessWidget {
  final String lawTitle, lawContent;
  const _LawPopupCard({required this.lawTitle, required this.lawContent});

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: _kDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _kGolden, width: 2),
          boxShadow: [BoxShadow(color: _kGolden.withOpacity(0.2), blurRadius: 15, spreadRadius: 2)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FutureBuilder<String>(
              future: languageProvider.translate(lawTitle),
              builder: (context, snapshot) {
                return Text(snapshot.data ?? lawTitle, style: TextStyle(color: _kGolden, fontWeight: FontWeight.bold, fontSize: isTablet ? 22 : 18), textAlign: TextAlign.center);
              },
            ),
            const Divider(color: _kGolden, height: 25, thickness: 1.5),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
              child: SingleChildScrollView(
                child: FutureBuilder<String>(
                  future: languageProvider.translate(lawContent),
                  builder: (context, snapshot) {
                    return Text(snapshot.data ?? lawContent, style: TextStyle(color: Colors.white70, fontSize: isTablet ? 16 : 14, fontStyle: FontStyle.italic, height: 1.4), textAlign: TextAlign.justify);
                  },
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(backgroundColor: _kGolden, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: FutureBuilder<String>(
                  future: languageProvider.translate("Close"),
                  builder: (context, snapshot) {
                    return Text(snapshot.data ?? "Close", style: TextStyle(color: _kDark, fontSize: isTablet ? 16 : 14, fontWeight: FontWeight.bold));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}