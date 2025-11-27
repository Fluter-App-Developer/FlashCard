import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/purchase_history_controller.dart';
import '../../controllers/language_provider.dart';
import '../../models/purchase_history_model.dart';

const Color _kGolden = Color(0xffCEA52F);
const Color _kDark = Color(0xFF0D0D0D);
const Color _kCard = Color(0xFF1C1C1C);

class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});

  // LOGIC: Date formatting methods (Remains the same)
  String _formatDate(String date) {
    try {
      final dt = DateTime.parse(date);
      return '${_getMonth(dt.month)} ${dt.day}, ${dt.year}';
    } catch (_) {
      return date;
    }
  }

  String _getMonth(int m) => const [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ][m - 1];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PurchaseHistoryController()..loadPurchaseHistory(),
      child: Consumer2<PurchaseHistoryController, LanguageProvider>(
        builder: (ctx, controller, lang, _) {
          return Scaffold(
            backgroundColor: _kDark,
            // ❌ Removed the default AppBar and replaced it with a custom header
            body: RefreshIndicator(
              color: _kGolden,
              backgroundColor: Colors.black,
              onRefresh: controller.loadPurchaseHistory,
              child: Container(
                // 💡 Background Gradient remains the same for the entire screen
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1),
                    radius: 1.2,
                    colors: [
                      _kGolden.withOpacity(0.08),
                      _kDark.withOpacity(0.95),
                      _kDark,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
                child: Column(
                  children: [
                    // ✅ Custom Header (Replaces AppBar)
                    _CustomHeader(lang: lang, ctx: ctx),
                    
                    // ✅ Main Content Area
                    Expanded(
                      child: controller.isLoading
                          ? const Center(child: CircularProgressIndicator(color: _kGolden))
                          : controller.errorMessage != null
                              ? Center(
                                  child: Text(
                                    controller.errorMessage!,
                                    style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                                  ),
                                )
                              : controller.purchases.isEmpty
                                  ? _EmptyState(lang: lang)
                                  : ListView.separated(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      itemCount: controller.purchases.length,
                                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                                      itemBuilder: (_, i) => _PurchaseCard(
                                        item: controller.purchases[i],
                                        lang: lang,
                                        formatDate: _formatDate,
                                      ),
                                    ),
                    ),
                  ],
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
// ✅ NEW WIDGET: Custom Header (for better look without AppBar's default height)
// -----------------------------------------------------------------------------

class _CustomHeader extends StatelessWidget {
  final LanguageProvider lang;
  final BuildContext ctx;

  const _CustomHeader({required this.lang, required this.ctx});

  @override
  Widget build(BuildContext context) {
    // Top Padding for status bar (to avoid overlapping)
    final topPadding = MediaQuery.paddingOf(context).top;

    return Padding(
      padding: EdgeInsets.only(top: topPadding + 8, bottom: 12, left: 16, right: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.arrow_back_ios_new, color: _kGolden, size: 20),
                ),
              ),
              
              // Title Text (Purchase History)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 40), // Offset for back button
                    child: _TransText(
                      future: lang.translate("Purchase History"),
                      style: const TextStyle(
                        color: _kGolden,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Separator Line (just below the header)
          Container(
            margin: const EdgeInsets.only(top: 8),
            color: _kGolden.withOpacity(0.2),
            height: 1,
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ WIDGETS REMAINING THE SAME (for logic and translation consistency)
// -----------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  final LanguageProvider lang;
  const _EmptyState({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kGolden.withOpacity(0.1),
              border: Border.all(color: _kGolden.withOpacity(0.3), width: 2),
            ),
            child: const Icon(Icons.shopping_bag_outlined, color: _kGolden, size: 48),
          ),
          const SizedBox(height: 20),
          _TransText(
            future: lang.translate("No purchase history found"),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _TransText(
            future: lang.translate("Start your collection in the Store!"),
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  final PurchaseHistory item;
  final LanguageProvider lang;
  final String Function(String) formatDate;

  const _PurchaseCard({
    required this.item,
    required this.lang,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = item.paymentStatus.toLowerCase() == "paid";
    final statusColor = isPaid ? const Color(0xFF4ADE80) : const Color(0xFFFB923C);

    return Container(
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kGolden.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _kGolden.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kGolden.withOpacity(0.3), width: 1.5),
              ),
              child: const Icon(Icons.receipt_long_rounded, color: _kGolden, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TransText(
                    future: lang.translate(item.book ?? "Book Purchase"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.white.withOpacity(0.5), size: 13),
                      const SizedBox(width: 6),
                      Text(
                        formatDate(item.purchaseDate),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _kGolden.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _kGolden.withOpacity(0.3), width: 1),
                        ),
                        child: Text(
                          "AED ${item.amount}",
                          style: const TextStyle(
                            color: _kGolden,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.paymentStatus._cap(),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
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
          ],
        ),
      ),
    );
  }
}

class _TransText extends StatelessWidget {
  final Future<String> future;
  final TextStyle? style;
  final TextAlign? align;

  const _TransText({required this.future, this.style, this.align});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: future,
      builder: (_, snap) => Text(snap.data ?? "", style: style, textAlign: align),
    );
  }
}

extension _StringExt on String {
  String _cap() => isEmpty ? this : this[0].toUpperCase() + substring(1).toLowerCase();
}