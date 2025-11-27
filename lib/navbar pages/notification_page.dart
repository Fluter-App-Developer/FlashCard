// 📄 notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/language_provider.dart';

const Color _kGolden = Color(0xffCEA52F);
const Color _kDark = Color(0xFF0D0D0D);
const Color _kCard = Color(0xFF1E1E1E);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsController controller;

  @override
  void initState() {
    super.initState();
    controller = NotificationsController();
    controller.fetchNotifications();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NotificationsController>(
      create: (_) => controller,
      child: Consumer2<NotificationsController, LanguageProvider>(
        builder: (ctx, notificationController, lang, _) {
          return Scaffold(
            backgroundColor: _kDark,
            body: RefreshIndicator(
              color: _kGolden,
              backgroundColor: Colors.black,
              onRefresh: notificationController.fetchNotifications,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.0, -1.2),
                    radius: 1.0,
                    colors: [
                      Color.fromARGB(255, 129, 99, 9),
                      Color.fromARGB(255, 49, 38, 4),
                      Colors.black
                    ],
                    stops: [0.0, 0.4, 1.0],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CustomHeader(lang: lang, ctx: ctx),

                      Expanded(
                        child: notificationController.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(color: _kGolden),
                              )
                            : notificationController.errorMessage != null
                                ? Center(
                                    child: _TransText(
                                      future: lang.translate("Failed to load notifications. Please try again."),
                                      style: const TextStyle(
                                          color: Colors.redAccent, fontSize: 14),
                                    ),
                                  )
                                : notificationController.notifications.isEmpty
                                    ? Center(
                                        child: _TransText(
                                          future: lang.translate("No notifications yet."),
                                          style: const TextStyle(
                                              color: Colors.white54, fontSize: 14),
                                        ),
                                      )
                                    : ListView.separated(
                                        physics: const BouncingScrollPhysics(),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                        itemCount: notificationController.notifications.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(height: 12),
                                        itemBuilder: (_, i) {
                                          final n = notificationController.notifications[i];
                                          return _NotifCard(
                                            lang: lang,
                                            title: n.title ?? "",
                                            message: n.message ?? "",
                                            time: n.createdAt ?? "",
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
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ Custom Header with Translated Title
// -----------------------------------------------------------------------------
class _CustomHeader extends StatelessWidget {
  final LanguageProvider lang;
  final BuildContext ctx;

  const _CustomHeader({required this.lang, required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12, left: 16, right: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(ctx),
            child: const Padding(
              padding: EdgeInsets.only(right: 12.0),
              child: Icon(Icons.arrow_back_ios_new, color: _kGolden, size: 20),
            ),
          ),
          _TransText(
            future: lang.translate("Notifications"),
            style: const TextStyle(
              color: _kGolden,
              fontWeight: FontWeight.w700,
              fontSize: 24,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ Notification Card - All Dynamic Text Translated
// -----------------------------------------------------------------------------
class _NotifCard extends StatelessWidget {
  final LanguageProvider lang;
  final String title, message, time;

  const _NotifCard({
    required this.lang,
    required this.title,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔔 Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.notifications_active_rounded, color: _kGolden, size: 20),
              const SizedBox(width: 8),

              // 🟡 Title (Translated from API)
              Expanded(
                child: _TransText(
                  future: lang.translate(title),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              // 🕓 Time (Static)
              Text(
                time,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: Colors.white10, height: 1),
          ),

          // 💬 Message (Translated)
          _TransText(
            future: lang.translate(message),
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ Translation Helper Widget (For any text in the screen)
// -----------------------------------------------------------------------------
class _TransText extends StatelessWidget {
  final Future<String> future;
  final TextStyle? style;
  final TextAlign? align;

  const _TransText({required this.future, this.style, this.align});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: future,
      builder: (_, snap) => Text(
        snap.data ?? "",
        style: style,
        textAlign: align,
      ),
    );
  }
}
