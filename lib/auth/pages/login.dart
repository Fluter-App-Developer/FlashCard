import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ebook_app/bottombar.dart';
import 'package:ebook_app/controllers/auth_controller.dart';
import 'package:ebook_app/controllers/language_provider.dart';
import 'signup.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _isPasswordHidden = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ Email validation (with basic typo check)
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your email";
    }

    final email = value.trim();
    final emailRegex =
        RegExp(r'^[\w\.\-]+@[a-zA-Z\d\.\-]+\.[a-zA-Z]{2,}$');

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

  // ✅ Password validation
  String? _validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your password";
    }
    if (value.length < 6) {
      return "Password must be at least 6 characters long";
    }
    return null;
  }

  // 🔹 Attempt Login Function
  void _attemptLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final result = await AuthController.login(
        context: context,
        email: email,
        password: password,
      );

      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -1.0),
            radius: 1.2,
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
                  // 🔹 App Logo instead of icon
                  Image.asset(
                    'assets/images/ebooklogo.png',
                    height: 100,
                    width: 100,
                  ),
                  const SizedBox(height: 14),

                // 🔹 Title (translatable)
FutureBuilder<String>(
  future: lang.translate("Welcome Back"),
  builder: (context, snapshot) => Text(
    snapshot.data ?? "Welcome Back",
    style: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: Colors.white70, // ✅ softer white for better contrast
    ),
  ),
),
const SizedBox(height: 25),


                  // 🔹 Email Field
                  _buildTextField(
                    controller: _emailController,
                    hint: lang.isEnglish
                        ? "Email Address"
                        : "Correo Electrónico",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 15),

                  // 🔹 Password Field
                  _buildTextField(
                    controller: _passwordController,
                    hint: lang.isEnglish
                        ? "Password"
                        : "Contraseña",
                    icon: Icons.lock,
                    obscureText: _isPasswordHidden,
                    validator: _validatePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordHidden
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                      onPressed: () => setState(
                          () => _isPasswordHidden = !_isPasswordHidden),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 🔹 Forgot Password (translated)
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordPage(),
                          ),
                        );
                      },
                      child: FutureBuilder<String>(
                        future: lang.translate("Forgot Password?"),
                        builder: (context, snapshot) => Text(
                          snapshot.data ?? "Forgot Password?",
                          style: const TextStyle(
                            color: Color(0xffCEA52F),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Login Button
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
                      onPressed: _isLoading ? null : _attemptLogin,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : FutureBuilder<String>(
                              future: lang.translate("Login >"),
                              builder: (context, snapshot) => Text(
                                snapshot.data ?? "Login >",
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FutureBuilder<String>(
                        future: lang.translate("Don’t have an account? "),
                        builder: (context, snapshot) => Text(
                          snapshot.data ?? "Don’t have an account? ",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupPage(),
                            ),
                          );
                        },
                        child: FutureBuilder<String>(
                          future: lang.translate("Sign Up"),
                          builder: (context, snapshot) => Text(
                            snapshot.data ?? "Sign Up",
                            style: const TextStyle(
                              color: Color(0xffCEA52F),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Custom TextField Builder
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white10,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xffCEA52F), width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
      ),
      validator: validator,
    );
  }
}
