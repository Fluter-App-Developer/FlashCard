import 'package:ebook_app/bottombar.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../controllers/read_mode_controller.dart';
import '../controllers/law_controller.dart';
import '../services/theme_service.dart';
import '../controllers/language_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  final _readModeController = Get.put(ReadModeController());
  final _lawsController = Get.put(LawsController());
  final _languageProvider = LanguageProvider();

  String selectedMode = "sequential";

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0), 
      end: Offset.zero
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _slideController.forward();
    _loadCurrentMode();
  }

  Future<void> _loadCurrentMode() async {
    if (_readModeController.currentMode.isEmpty) {
      await _readModeController.fetchReadMode();
    }
    setState(() => selectedMode = _readModeController.currentMode);
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _closeSettings() {
    _slideController.reverse().then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _showSnack(String msg, {bool success = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _changeReadMode(String mode) async {
    if (selectedMode == mode) return;
    await _readModeController.updateReadMode(mode);

    if (_readModeController.errorMessage != null) {
      _showSnack(_readModeController.errorMessage!, success: false);
      return;
    }

    setState(() => selectedMode = mode);

    int bookId = _readModeController.selectedBookId ?? 1;
    await _lawsController.fetchLaws(bookId);

    final title = await _languageProvider.translate("Mode Updated");
    final message = await _languageProvider.translate(
      mode == "shuffle" ? "Shuffle mode activated 🎲" : "Sequential mode activated 📖"
    );

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1506),
      body: SlideTransition(
        position: _slideAnimation,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3D3418), Color(0xFF2A2310), Color(0xFF1C1506)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildPremiumCard(),
                      const SizedBox(height: 32),
                      FutureBuilder<String>(
                        future: _languageProvider.translate("Study Mode"),
                        builder: (_, snap) => _buildSectionTitle(snap.data ?? "Study Mode"),
                      ),
                      const SizedBox(height: 16),
                      _buildModeCard(
                        icon: Icons.format_list_numbered_rounded,
                        titleFuture: _languageProvider.translate("Sequential Mode"),
                        descFuture: _languageProvider.translate("Study laws in order from 1 to 48"),
                        mode: "sequential",
                      ),
                      const SizedBox(height: 12),
                      _buildModeCard(
                        icon: Icons.shuffle_rounded,
                        titleFuture: _languageProvider.translate("Shuffle Mode"),
                        descFuture: _languageProvider.translate("Random order for better retention"),
                        mode: "shuffle",
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF3D3418).withOpacity(0.4), Colors.transparent],
        ),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
            ),
            child: IconButton(
              onPressed: _closeSettings,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: const Color(0xFFD4AF37),
              splashRadius: 24,
            ),
          ),
          const SizedBox(width: 16),
          FutureBuilder<String>(
            future: _languageProvider.translate("Settings"),
            builder: (_, snap) => Text(
              snap.data ?? "Settings",
              style: const TextStyle(
                fontFamily: 'Cinzel',
                color: Color(0xFFD4AF37),
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3D2F1F), Color(0xFF2A1F14), Color(0xFF1A120B)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.1),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
            ),
            child: const Icon(FontAwesomeIcons.crown, color: Color(0xFFDAA520), size: 32),
          ),
          const SizedBox(height: 16),
          FutureBuilder<String>(
            future: _languageProvider.translate("Premium Access"),
            builder: (_, snap) => Text(
              snap.data ?? "Premium Access",
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: _languageProvider.translate("Unlock the complete 48 laws experience"),
            builder: (_, snap) => Text(
              snap.data ?? "Unlock the complete 48 laws experience",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFD4AF37)]),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 2)),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FutureBuilder<String>(
                        future: _languageProvider.translate("Unlock Premium"),
                        builder: (_, snap) => Text(
                          snap.data ?? "Unlock Premium",
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "\$2.99",
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Cinzel',
        color: Color(0xFFC8A876),
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildModeCard({
    required IconData icon,
    required Future<String> titleFuture,
    required Future<String> descFuture,
    required String mode,
  }) {
    final isSelected = selectedMode == mode;
    return GestureDetector(
      onTap: () => _changeReadMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF3D2F1F), Color(0xFF2A1F14)],
                )
              : LinearGradient(
                  colors: [Colors.white.withOpacity(0.03), Colors.white.withOpacity(0.01)],
                ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.5) : Colors.white.withOpacity(0.1),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.15) : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.3) : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Icon(icon, color: isSelected ? const Color(0xFFD4AF37) : Colors.white54, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<String>(
                    future: titleFuture,
                    builder: (_, snap) => Text(
                      snap.data ?? "",
                      style: TextStyle(
                        color: isSelected ? const Color(0xFFD4AF37) : Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FutureBuilder<String>(
                    future: descFuture,
                    builder: (_, snap) => Text(
                      snap.data ?? "",
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isSelected ? const Color(0xFFD4AF37) : Colors.white.withOpacity(0.3),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
