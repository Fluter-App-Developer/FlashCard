import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import 'package:ebook_app/controllers/profile_controller.dart';
import 'package:ebook_app/services/favorites_service.dart';
import 'package:ebook_app/widgets/responsive_header.dart';
import 'package:ebook_app/navbar pages/notification_page.dart';
import 'package:ebook_app/navbar pages/purchase_history_screen.dart';
import 'package:ebook_app/controllers/language_provider.dart';
import 'package:ebook_app/controllers/auth_controller.dart';
import 'package:ebook_app/auth/pages/login.dart';

class Profilepage extends StatefulWidget {
  const Profilepage({super.key});

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

class _ProfilepageState extends State<Profilepage>
    with AutomaticKeepAliveClientMixin {
  final FavoritesService _favoritesService = FavoritesService();
  late ProfileController _controller;
  bool _isControllerInitialized = false;
  bool _networkError = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _favoritesService.addListener(_onFavoritesChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isControllerInitialized) {
      _controller = ProfileController();
      _loadUserProfileSafe();
      _isControllerInitialized = true;
    }
  }

  Future<void> _loadUserProfileSafe() async {
    setState(() => _networkError = false);
    try {
      await _controller.loadUserProfile();
    } on SocketException {
      setState(() => _networkError = true);
    } catch (_) {
      setState(() => _networkError = true);
    }
  }

  @override
  void dispose() {
    _favoritesService.removeListener(_onFavoritesChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }
// 🔹 Pick image (works for both web & mobile) - simplified
Future<void> _pickAndUploadImage() async {
  try {
    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.bytes != null) {
        await _controller.uploadProfileImage(
          imageBytes: result.files.single.bytes!,
          fileName: result.files.single.name,
        );
        setState(() {}); // Refresh UI after upload
      }
    } else {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        await _controller.uploadProfileImage(imagePath: pickedFile.path);
        setState(() {}); // Refresh UI after upload
      }
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Image upload failed: $e")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    super.build(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final languageProvider = Provider.of<LanguageProvider>(context);

    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<ProfileController>(
        builder: (context, controller, _) {
          return SafeArea(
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
                child: _networkError
                    ? _buildNetworkError(context, languageProvider)
                    : controller.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xffCEA52F),
                            ),
                          )
                        : controller.errorMessage != null
                            ? _buildErrorState(
                                context, controller.errorMessage!, languageProvider)
                            : controller.profileData == null
                                ? FutureBuilder<String>(
                                    future: languageProvider
                                        .translate("No profile data available"),
                                    builder: (context, snapshot) {
                                      return Center(
                                        child: Text(
                                          snapshot.data ??
                                              "No profile data available",
                                          style:
                                              const TextStyle(color: Colors.white),
                                        ),
                                      );
                                    },
                                  )
                                : SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 40 : 20,
                                        vertical: isTablet ? 30 : 20,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const ResponsiveHeader(),
                                          const SizedBox(height: 30),
                                          _buildProfileInfo(controller, languageProvider),
                                          const SizedBox(height: 30),
                                          _buildStats(controller, languageProvider),
                                          const SizedBox(height: 25),
                                          _buildLearningProgress(controller, languageProvider),
                                          const SizedBox(height: 15),
                                          _buildPurchaseHistory(context, languageProvider),
                                          const SizedBox(height: 15),
                                          _buildNotifications(context, languageProvider),
                                          const SizedBox(height: 15),
                                          _buildLogoutSection(context, languageProvider),
                                          const SizedBox(height: 50),
                                        ],
                                      ),
                                    ),
                                  ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 🔹 Network error UI
  Widget _buildNetworkError(
      BuildContext context, LanguageProvider languageProvider) {
    return FutureBuilder(
      future: Future.wait([
        languageProvider.translate("Network Error"),
        languageProvider.translate("Please check your connection and try again"),
        languageProvider.translate("Retry"),
      ]),
      builder: (context, snapshot) {
        final texts = snapshot.data ??
            ["Network Error", "Please check your connection and try again", "Retry"];
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.redAccent, size: 60),
              const SizedBox(height: 12),
              Text(
                texts[0],
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
              const SizedBox(height: 6),
              Text(
                texts[1],
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffCEA52F),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _loadUserProfileSafe,
                icon: const Icon(Icons.refresh, color: Colors.black),
                label: Text(
                  texts[2],
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
// 🔹 API error UI
Widget _buildErrorState(
  BuildContext context,
  String message,
  LanguageProvider languageProvider,
) {
  return FutureBuilder<String>(
    future: languageProvider.translate("Something went wrong, please try again."),
    builder: (context, snapshot) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
            const SizedBox(height: 10),
            Text(
              snapshot.data ?? "Something went wrong, please try again.",
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadUserProfileSafe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffCEA52F),
              ),
              child: const Text("Retry", style: TextStyle(color: Colors.black)),
            )
          ],
        ),
      );
    },
  );
}
Widget _buildProfileInfo(ProfileController controller, LanguageProvider lang) {
  final user = controller.profileData?.user;
  final imageUrl = user?.profileImage ?? '';
  final name = user?.name ?? '';
  final email = user?.email ?? '';

  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: const Color.fromARGB(120, 206, 165, 47),
              backgroundImage:
                  imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: imageUrl.isEmpty && !controller.isUploading
                  ? const Icon(Icons.person,
                      size: 45, color: Color(0xffCEA52F))
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 2,
              child: InkWell(
               onTap: controller.isUploading ? null : _pickAndUploadImage,

                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xffCEA52F),
                  ),
                  child: controller.isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.camera_alt,
                          size: 16, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // ✅ Name in yellow bold
        if (name.isNotEmpty)
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'serif',
              color: Color(0xffCEA52F), // yellow color
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        const SizedBox(height: 6),
        // ✅ Email in white70 so it's visible
        if (email.isNotEmpty)
          Text(
            email,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
      ],
    ),
  );
}


// ✅ Updated Stats Section (null-safe)
Widget _buildStats(ProfileController c, LanguageProvider lang) {
  return Row(
    children: [
      FutureBuilder<String>(
        future: lang.translate("Favorites"),
        builder: (context, snapshot) => _StatCard(
          icon: Icons.favorite_border,
          value: '${c.profileData?.userFavouritesCount ?? 0}',
          label: snapshot.data ?? "Favorites",
        ),
      ),
      const SizedBox(width: 12),
      FutureBuilder<String>(
        future: lang.translate("Completed"),
        builder: (context, snapshot) => _StatCard(
          icon: Icons.checklist_outlined,
          value: '${c.profileData?.userReadsCount ?? 0}',
          label: snapshot.data ?? "Completed",
        ),
      ),
      const SizedBox(width: 12),
      FutureBuilder<String>(
        future: lang.translate("Remaining"),
        builder: (context, snapshot) => _StatCard(
          icon: Icons.casino_outlined,
          value: '${c.profileData?.userRemainingCount ?? 0}',
          label: snapshot.data ?? "Remaining",
        ),
      ),
    ],
  );
}

// ✅ Updated Learning Progress (null-safe)
Widget _buildLearningProgress(ProfileController c, LanguageProvider lang) {
  final progress = (c.profileData?.completionPercentage ?? 0).toDouble();

  return _SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<String>(
          future: lang.translate("Learning Progress"),
          builder: (context, snapshot) => Text(
            snapshot.data ?? "Learning Progress",
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FutureBuilder<String>(
              future: lang.translate("Laws Completed"),
              builder: (context, snapshot) => Text(
                snapshot.data ?? "Laws Completed",
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            Text(
              '${progress.toStringAsFixed(0)}%',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress / 100,
            minHeight: 6,
            backgroundColor: Colors.white12,
            valueColor:
                const AlwaysStoppedAnimation<Color>(Color(0xffCEA52F)),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildPurchaseHistory(
      BuildContext context, LanguageProvider lang) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PurchaseHistoryScreen()),
        );
      },
      child: _SectionCard(
        child: Row(
          children: [
            const _TileIcon(icon: Icons.receipt_long),
            const SizedBox(width: 12),
            Expanded(
              child: FutureBuilder(
                future: Future.wait([
                  lang.translate("Purchase History"),
                  lang.translate("View your transactions"),
                ]),
                builder: (context, snapshot) {
                  final data =
                      snapshot.data ?? ["Purchase History", "View your transactions"];
                  return _TileTexts(title: data[0], subtitle: data[1]);
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNotifications(
      BuildContext context, LanguageProvider lang) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        );
        _loadUserProfileSafe();
      },
      child: _SectionCard(
        child: Row(
          children: [
            const _TileIcon(icon: Icons.notifications_none),
            const SizedBox(width: 12),
            Expanded(
              child: FutureBuilder(
                future: Future.wait([
                  lang.translate("Notifications"),
                  lang.translate("Manage notification preferences"),
                ]),
                builder: (context, snapshot) {
                  final data = snapshot.data ??
                      ["Notifications", "Manage notification preferences"];
                  return _TileTexts(title: data[0], subtitle: data[1]);
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutSection(
      BuildContext context, LanguageProvider lang) {
    return FutureBuilder<String>(
      future: lang.translate("Logout"),
      builder: (context, snapshot) {
        final logoutText = snapshot.data ?? "Logout";
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) {
                return AlertDialog(
                  backgroundColor: const Color(0xFF1A1A1A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: FutureBuilder<String>(
                    future: lang.translate("Confirm Logout"),
                    builder: (context, snap1) => Text(
                      snap1.data ?? "Confirm Logout",
                      style: const TextStyle(
                        color: Color(0xFFFFD700),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  content: FutureBuilder<String>(
                    future: lang.translate("Are you sure you want to log out?"),
                    builder: (context, snap2) => Text(
                      snap2.data ?? "Are you sure you want to log out?",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: FutureBuilder<String>(
                        future: lang.translate("Cancel"),
                        builder: (context, snap3) => Text(
                          snap3.data ?? "Cancel",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: FutureBuilder<String>(
                        future: lang.translate("Logout"),
                        builder: (context, snap4) => Text(
                          snap4.data ?? "Logout",
                          style:
                              const TextStyle(color: Color(0xFFFFD700)),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );

            if (confirm == true) {
              await AuthController.logout(context);
            }
          },
          child: _SectionCard(
            child: Row(
              children: [
                const _TileIcon(icon: Icons.logout),
                const SizedBox(width: 12),
                Text(
                  logoutText,
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// 🔹 Reusable Widgets (unchanged)
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatCard({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xffCEA52F), width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xffCEA52F), size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff1c1c1c),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffCEA52F), width: 0.7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TileIcon extends StatelessWidget {
  final IconData icon;
  const _TileIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xff2a2a2a),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: const Color(0xffCEA52F), size: 20),
    );
  }
}

class _TileTexts extends StatelessWidget {
  final String title;
  final String subtitle;
  const _TileTexts({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }
}
