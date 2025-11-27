import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ebook_app/services/api_service.dart';
import 'package:ebook_app/models/store_data_model.dart';
import 'package:ebook_app/widgets/responsive_header.dart';
import 'checkout_screen.dart';
import '../controllers/language_provider.dart';

const Color _kGoldenColor = Color(0xffCEA52F);
const Color _kCardBgColor = Color(0xff1c1c1c);
const Color _kLockedCardStart = Color(0xFF38301B);
const Color _kLockedCardEnd = Color(0xFF1F1A10);
const Color _kUnlockedCardColor = Color(0xFF4C4222);

class Storepage extends StatefulWidget {
  const Storepage({super.key});

  @override
  State<Storepage> createState() => _StorepageState();
}

class _StorepageState extends State<Storepage> {
  late Future<StoreData> _storeDataFuture;

  @override
  void initState() {
    super.initState();
    _storeDataFuture = ApiService.fetchStoreData();
  }

  Future<void> _refreshStore() async {
    setState(() {
      _storeDataFuture = ApiService.fetchStoreData();
    });
  }

  Future<void> _launchAmazon(String url) async {
    final uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open the Amazon link")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error opening link: $e")));
    }
  }

  void _showImagePopup(String imagePath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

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
          child: RefreshIndicator(
            color: _kGoldenColor,
            onRefresh: _refreshStore,
            child: FutureBuilder<StoreData>(
              future: _storeDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _kGoldenColor),
                  );
                }

                if (snapshot.hasError) {
                  final error = snapshot.error;
                  String errorMsg = "An error occurred. Please try again.";
                  IconData icon = Icons.error_outline;
                  if (error is SocketException) {
                    errorMsg = "Network error — please check your connection.";
                    icon = Icons.wifi_off;
                  }

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: Colors.redAccent, size: 50),
                          const SizedBox(height: 16),
                          Text(
                            errorMsg,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.black,
                            ),
                            onPressed: _refreshStore,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kGoldenColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            label: const Text(
                              "Try Again",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final storeData = snapshot.data;
                if (storeData == null) {
                  return const Center(
                    child: Text(
                      "No data available",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final bool isPremium = storeData.isPremium;
                final books = storeData.completeBooks;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: isTablet ? 40 : 30,
                          left: isTablet ? 40 : 20,
                          right: isTablet ? 40 : 20,
                        ),
                        child: const ResponsiveHeader(),
                      ),
                      SizedBox(height: isTablet ? 25 : 15),
                      const Text(
                        "My E-Books",
                        style: TextStyle(
                          color: _kGoldenColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Unlock premium features and get exclusive books.",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontFamily: 'Georgia',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: isTablet ? 30 : 20),

                      // Premium Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: isPremium
                            ? _buildUnlockedPremiumCard()
                            : _buildLockedPremiumCard(context),
                      ),
                      const SizedBox(height: 25),

                      // Available Books Section
                      const Text(
                        "Available Books",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 10),

                      for (var book in books)
                        _buildBookCard(
                          book: book,
                          onPressed: () => _launchAmazon(book.amazonLink),
                        ),

                      const SizedBox(height: 30),

                      // 🔹 Upcoming Books Section
                      const Text(
                        "Upcoming Books",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Local images & popup
                      _buildUpcomingBookCard(
                        title: "The 48 Laws Of Divine Power",
                        author: "Dr. C. Errol Ball",
                        image: "assets/images/ebook5.jpg",
                      ),
                      _buildUpcomingBookCard(
                        title: "Naked In The Garden",
                        author: "Dr. C. Errol Ball",
                        image: "assets/images/ebook1.jpeg",
                      ),
                      _buildUpcomingBookCard(
                        title: "Faith Walkers",
                        author: "Dr. C. Errol Ball",
                        image: "assets/images/ebook2.jpeg",
                      ),
                      _buildUpcomingBookCard(
                        title: "Echoes Of The Absent",
                        author: "Dr. C. Errol Ball",
                        image: "assets/images/ebook3.jpeg",
                      ),
                      _buildUpcomingBookCard(
                        title: "Tamar's Hope",
                        author: "Dr. C. Errol Ball",
                        image: "assets/images/ebook4.jpeg",
                      ),

                      const SizedBox(height: 30),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildStaticBundleCard(),
                      ),
                      const SizedBox(height: 70),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockedPremiumCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_kLockedCardStart, _kLockedCardEnd],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: _kGoldenColor, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(FontAwesomeIcons.crown, color: _kGoldenColor, size: 40),
          const SizedBox(height: 20),
          const Text(
            "Premium Access",
            style: TextStyle(
              color: _kGoldenColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              fontFamily: 'Georgia',
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Unlock the complete 48 laws experience",
            style: TextStyle(color: Colors.white70, fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CheckoutScreen(bookId: 1),
                ),
              ).then((_) => _refreshStore());
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: _kGoldenColor,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: const Text(
              "Unlock Premium",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockedPremiumCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: _kUnlockedCardColor,
        border: Border.all(color: _kGoldenColor, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, color: _kGoldenColor, size: 45),
          SizedBox(height: 10),
          Text(
            "Premium Access UNLOCKED",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            "Enjoy the complete 48 laws experience!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard({required Book book, required VoidCallback onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: _kCardBgColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              child: Image.network(
                book.image,
                width: 90,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  width: 90,
                  height: 100,
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "\$${book.price}",
                      style: const TextStyle(
                        color: _kGoldenColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: onPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kGoldenColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Buy Now",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingBookCard({
    required String title,
    required String author,
    required String image,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: _kCardBgColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _showImagePopup(image),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                ),
                child: Image.asset(
                  image,
                  width: 90,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "By $author",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kGoldenColor,
                        disabledBackgroundColor: _kGoldenColor,
                      ),
                      child: const Text(
                        "Coming Soon",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildStaticBundleCard() {
  return Container(
    padding: const EdgeInsets.all(25),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [_kLockedCardStart, _kLockedCardEnd],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      border: Border.all(color: _kGoldenColor, width: 2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        const Text(
          "Special Bundle Offer",
          style: TextStyle(
            color: _kGoldenColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Get premium access + "The 48 Laws of Divine Power" at a discounted price.',
          style: TextStyle(color: Colors.white70, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 15),
        const Text(
          "\$8.99 total",
          style: TextStyle(
            color: _kGoldenColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          "(Valued at 2.99 + 7.99 = \$10.98)",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: _kGoldenColor,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          ),
          child: const Text(
            "Coming Soon",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}
