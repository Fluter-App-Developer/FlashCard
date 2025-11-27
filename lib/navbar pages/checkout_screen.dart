import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:ebook_app/services/api_service.dart';
import '../controllers/language_provider.dart';

class CheckoutScreen extends StatefulWidget {
  final int? bookId;
  const CheckoutScreen({super.key, this.bookId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _autofilling = true;
  bool _isHovered = false;
  final double staticPrice = 2.99;

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipController = TextEditingController();
  final countryController = TextEditingController();
  final addressController = TextEditingController();

  static const Color _goldenColor = Color(0xffCEA52F);
  static const Color _darkBg = Color(0xff0A0A0A);
  static const Color _cardBg = Color(0xff1A1A1A);
  static const Color _stripeColor = Color(0xff635BFF);

  @override
  void initState() {
    super.initState();
    _loadBillingDetails();
  }

  Future<void> _loadBillingDetails() async {
    try {
      final billing = await ApiService.fetchBillingDetails();
      if (billing != null) {
        setState(() {
          firstNameController.text = billing["firstname"] ?? "";
          lastNameController.text = billing["lastname"] ?? "";
          emailController.text = billing["email"] ?? "";
          phoneController.text = billing["phone"] ?? "";
          cityController.text = billing["city"] ?? "";
          stateController.text = billing["state"] ?? "";
          zipController.text = billing["zip"] ?? "";
          countryController.text = billing["country"] ?? "";
          addressController.text = billing["address"] ?? "";
        });
      }
    } catch (e) {
      debugPrint("Error autofilling billing: $e");
    } finally {
      setState(() => _autofilling = false);
    }
  }

  Future<void> _submitCheckout() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final clientSecret = await ApiService.createStripePaymentIntent(staticPrice.toString());
      if (clientSecret == null) throw Exception("Failed to create payment intent");

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: "Ebook App",
          style: ThemeMode.dark,
          billingDetails: BillingDetails(
            email: emailController.text.trim(),
            name: "${firstNameController.text.trim()} ${lastNameController.text.trim()}",
            phone: phoneController.text.trim(),
            address: Address(
              city: cityController.text.trim(),
              country: countryController.text.trim(),
              line1: addressController.text.trim(),
              line2: '',
              state: stateController.text.trim(),
              postalCode: zipController.text.trim(),
            ),
          ),
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      final res = await ApiService.submitCheckout(
        firstname: firstNameController.text.trim(),
        lastname: lastNameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        zip: zipController.text.trim(),
        country: countryController.text.trim(),
        paymentType: "stripe",
        price: staticPrice.toString(),
        bookId: widget.bookId,
      );

      if (res["success"] == true) {
        await ApiService.updateStoreAfterCheckout();
        _showSuccessDialog(message: res["message"] ?? "Order placed successfully!", orderNo: res["order_no"] ?? "");
      } else {
        _showError(res["message"] ?? "Checkout failed. Please try again.");
      }
    } on StripeException catch (e) {
      _showError("Payment cancelled or failed: ${e.error.localizedMessage}");
    } catch (e) {
      _showError("Something went wrong: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSuccessDialog({required String message, required String orderNo}) {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => FutureBuilder(
        future: Future.wait([
          lang.translate("Order Successful!"),
          lang.translate(message),
          lang.translate("Order No:"),
          lang.translate("OK"),
        ]),
        builder: (context, snap) {
          final data = snap.data;
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_cardBg, _darkBg],
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: _goldenColor.withOpacity(0.3), width: 1),
                boxShadow: [
                  BoxShadow(color: _goldenColor.withOpacity(0.2), blurRadius: 30, spreadRadius: 5),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [_goldenColor.withOpacity(0.3), _goldenColor.withOpacity(0.1)],
                      ),
                    ),
                    child: const Icon(Icons.check_circle, color: _goldenColor, size: 60),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    data != null ? data[0] : "Order Successful!",
                    style: const TextStyle(color: _goldenColor, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    data != null ? data[1] : message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _goldenColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _goldenColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      "${data != null ? data[2] : "Order No:"} $orderNo",
                      style: const TextStyle(color: _goldenColor, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1.5),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _goldenColor,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 5,
                      ),
                      child: Text(
                        data != null ? data[3] : "OK",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showError(String message) async {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final translated = await lang.translate(message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(translated, style: const TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: _darkBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _goldenColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: FutureBuilder<String>(
          future: lang.translate("Checkout"),
          builder: (_, snap) => Text(
            snap.data ?? "Checkout",
            style: const TextStyle(color: _goldenColor, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
      ),
      body: _autofilling || _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [_goldenColor.withOpacity(0.3), _goldenColor.withOpacity(0.1)]),
                    ),
                    child: const CircularProgressIndicator(color: _goldenColor, strokeWidth: 3),
                  ),
                  const SizedBox(height: 20),
                  FutureBuilder<String>(
                    future: lang.translate(_autofilling ? "Loading details..." : "Processing payment..."),
                    builder: (_, snap) => Text(
                      snap.data ?? (_autofilling ? "Loading details..." : "Processing payment..."),
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 120),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_goldenColor.withOpacity(0.2), _goldenColor.withOpacity(0.05)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _goldenColor.withOpacity(0.3), width: 1),
                      boxShadow: [BoxShadow(color: _goldenColor.withOpacity(0.1), blurRadius: 20, spreadRadius: 2)],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: _goldenColor.withOpacity(0.1)),
                          child: const Icon(Icons.workspace_premium, color: _goldenColor, size: 40),
                        ),
                        const SizedBox(height: 15),
                        FutureBuilder<String>(
                          future: lang.translate("Premium Access"),
                          builder: (_, snap) => Text(
                            snap.data ?? "Premium Access",
                            style: const TextStyle(color: _goldenColor, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder<String>(
                          future: lang.translate("Unlock unlimited content"),
                          builder: (_, snap) => Text(
                            snap.data ?? "Unlock unlimited content",
                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14, letterSpacing: 0.5),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("\$", style: TextStyle(color: _goldenColor, fontSize: 24, fontWeight: FontWeight.bold)),
                            Text(staticPrice.toStringAsFixed(2), style: const TextStyle(color: _goldenColor, fontSize: 48, fontWeight: FontWeight.bold, height: 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FutureBuilder<String>(
                            future: lang.translate("Billing Information"),
                            builder: (_, snap) => Text(
                              snap.data ?? "Billing Information",
                              style: const TextStyle(color: _goldenColor, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(child: _buildField(lang, firstNameController, "First Name")),
                              const SizedBox(width: 15),
                              Expanded(child: _buildField(lang, lastNameController, "Last Name")),
                            ],
                          ),
                          _buildField(lang, emailController, "Email", keyboard: TextInputType.emailAddress, icon: Icons.email_outlined),
                          _buildField(lang, phoneController, "Phone", keyboard: TextInputType.phone, icon: Icons.phone_outlined),
                          _buildField(lang, addressController, "Address", isOptional: true, icon: Icons.home_outlined),
                          Row(
                            children: [
                              Expanded(child: _buildField(lang, zipController, "Zip Code")),
                              const SizedBox(width: 15),
                              Expanded(child: _buildField(lang, cityController, "City")),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(child: _buildField(lang, stateController, "State")),
                              const SizedBox(width: 15),
                              Expanded(child: _buildField(lang, countryController, "Country")),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _isHovered = true),
                      onExit: (_) => setState(() => _isHovered = false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        width: 300,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            colors: _isHovered 
                              ? [const Color(0xff7C3AED), const Color(0xff5B21B6)]
                              : [_goldenColor, _goldenColor.withOpacity(0.9)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_isHovered ? const Color(0xff7C3AED) : _goldenColor).withOpacity(0.5),
                              blurRadius: _isHovered ? 30 : 15,
                              spreadRadius: _isHovered ? 5 : 0,
                              offset: Offset(0, _isHovered ? 8 : 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _submitCheckout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Icon(
                                  _isHovered ? Icons.payment : Icons.lock_outline,
                                  key: ValueKey(_isHovered),
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 300),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _isHovered ? 17 : 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                                child: FutureBuilder<String>(
                                  future: lang.translate(_isHovered ? "Pay with Stripe" : "Complete Payment"),
                                  builder: (_, snap) => Text(snap.data ?? (_isHovered ? "Pay with Stripe" : "Complete Payment")),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user, color: Colors.white.withOpacity(0.4), size: 16),
                      const SizedBox(width: 8),
                      FutureBuilder<String>(
                        future: lang.translate("Secured by Stripe"),
                        builder: (_, snap) => Text(
                          snap.data ?? "Secured by Stripe",
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12, letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildField(LanguageProvider lang, TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text, bool isOptional = false, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: FutureBuilder<String>(
        future: lang.translate(label),
        builder: (_, snap) => TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: (v) => isOptional ? null : (v == null || v.isEmpty ? (snap.data ?? "Required") : null),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            labelText: snap.data ?? label,
            labelStyle: TextStyle(color: _goldenColor.withOpacity(0.7), fontSize: 14),
            prefixIcon: icon != null ? Icon(icon, color: _goldenColor.withOpacity(0.5), size: 20) : null,
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.1), width: 1), borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: _goldenColor, width: 2), borderRadius: BorderRadius.circular(12)),
            errorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.redAccent, width: 1), borderRadius: BorderRadius.circular(12)),
            focusedErrorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.redAccent, width: 2), borderRadius: BorderRadius.circular(12)),
            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipController.dispose();
    countryController.dispose();
    addressController.dispose();
    super.dispose();
  }
}
