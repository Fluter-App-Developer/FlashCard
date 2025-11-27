import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/language_provider.dart';
import '../../services/api_service.dart';
import 'login.dart';
import 'otp_screen.dart';

// 🔹 Reusable widget to display translated text safely
class TranslatedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? align;

  const TranslatedText(
    this.text, {
    super.key,
    this.style,
    this.align,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    return FutureBuilder<String>(
      future: lang.translate(text),
      builder: (context, snapshot) => Text(
        snapshot.data ?? text,
        style: style,
        textAlign: align,
      ),
    );
  }
}

// ------------------------------------------------------------
// 🔹 Forgot Password Page (Fully Translated)
// ------------------------------------------------------------
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // ✅ Email Validation
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your email";
    }

    final email = value.trim();
    final emailRegex = RegExp(r'^[\w\.\-]+@[a-zA-Z\d\.\-]+\.[a-zA-Z]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      return "Enter a valid email address";
    }

    final typos = {
      "gmil.com": "gmail.com",
      "gmai.com": "gmail.com",
      "gnail.com": "gmail.com",
      "yaho.com": "yahoo.com",
      "hotmal.com": "hotmail.com",
      "outlok.com": "outlook.com",
    };

    for (var typo in typos.keys) {
      if (email.endsWith(typo)) {
        return "Did you mean ${typos[typo]} ?";
      }
    }

    return null;
  }

  // ✅ Send Reset Link Function
  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    print("📩 Sending OTP request for: $email");

    try {
      final res = await ApiService.sendForgotPasswordOtp(email);
      print("✅ API Response: $res");

      final message = res["message"]?.toString() ?? "";
      final otpSent = message.toLowerCase().contains("otp has been sent");

      if (res["success"] == true || otpSent) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : "OTP sent successfully!",
            ),
            backgroundColor: Colors.green,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 800));

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(email: email),
            ),
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isNotEmpty ? message : "Failed to send OTP.",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("⚠️ Exception during OTP send: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ------------------------------------------------------------
  // 🔹 UI BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🔹 Logo
                  Image.asset(
                    'assets/images/ebooklogo.png',
                    height: 100,
                    width: 100,
                  ),
                  const SizedBox(height: 20),

                  // 🔹 Title
                  const TranslatedText(
                    "Forgot Password",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 🔹 Subtitle
                  const TranslatedText(
                    "Type your email and we’ll send a code to your inbox to verify your account.",
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // 🔹 Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white12,
                      hintText: lang.isEnglish
                          ? "Enter your email"
                          : "Ingrese su correo electrónico",
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.email_outlined,
                          color: Colors.white70),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xffCEA52F),
                          width: 1.5,
                        ),
                      ),
                      errorStyle: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Send OTP Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffCEA52F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                      onPressed: _isLoading ? null : _sendResetLink,
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Color(0xffCEA52F),
                            )
                          : const TranslatedText(
                              "Send OTP",
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Back to Login
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
                      );
                    },
                    child: const TranslatedText(
                      "< Back to Login",
                      style: TextStyle(
                        color: Color(0xffCEA52F),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
