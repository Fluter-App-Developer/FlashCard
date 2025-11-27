import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ebook_app/controllers/language_provider.dart';
import '../../services/api_service.dart';
import 'login.dart';

// 🔹 Reusable translated text widget (uses LanguageProvider)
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
// 🔹 RESET PASSWORD SCREEN (Fully Translated)
// ------------------------------------------------------------
class ResetPasswordScreen extends StatefulWidget {
  final String token;
  const ResetPasswordScreen({super.key, required this.token});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _unfocusAll() => FocusScope.of(context).unfocus();

  // ✅ Password validation
  String? _validatePassword(String? password) {
    if (password == null || password.trim().isEmpty) {
      return "Please enter your password";
    }
    if (password.length < 8) {
      return "Password must be at least 8 characters long";
    }
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{8,}$')
        .hasMatch(password)) {
      return "Include letters and numbers for a stronger password";
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please confirm your password";
    }
    if (value != _passwordController.text.trim()) {
      return "Passwords do not match";
    }
    return null;
  }

  // ✅ Reset Password Function
  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    _unfocusAll();
    setState(() => _isLoading = true);

    try {
      final res = await ApiService.resetPassword(
        token: widget.token,
        password: _passwordController.text.trim(),
        confirmPassword: _confirmController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res["success"] == true) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const TranslatedText(
              "✅ Password Reset Successful",
              style: TextStyle(color: Color(0xffCEA52F)),
            ),
            content: TranslatedText(
              res["message"] ?? "Your password has been reset successfully.",
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
                child: const TranslatedText(
                  "OK",
                  style: TextStyle(color: Color(0xffCEA52F)),
                ),
              ),
            ],
          ),
        );
      } else {
        _showError(res["message"] ?? "Password reset failed");
      }
    } catch (e) {
      if (mounted) {
        _showError("Something went wrong: $e");
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  // ------------------------------------------------------------
  // 🔹 UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return GestureDetector(
      onTap: _unfocusAll,
      child: Scaffold(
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
                  children: [
                    // 🔹 Logo
                    Image.asset("assets/images/ebooklogo.png", height: 100),
                    const SizedBox(height: 14),

                    // 🔹 Title
                    const TranslatedText(
                      "Reset Password",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // 🔑 New Password Field
                    _buildTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      hint: lang.isEnglish
                          ? "New Password (min 8 chars)"
                          : "Nueva Contraseña (mínimo 8 caracteres)",
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white70,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 15),

                    // 🔑 Confirm Password Field
                    _buildTextField(
                      controller: _confirmController,
                      focusNode: _confirmFocus,
                      hint: lang.isEnglish
                          ? "Confirm New Password"
                          : "Confirmar Nueva Contraseña",
                      obscureText: _obscureConfirm,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white70,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: 30),

                    // 🔹 Reset Button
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
                        onPressed: _isLoading ? null : _resetPassword,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Color(0xffCEA52F),
                              )
                            : const TranslatedText(
                                "Reset Password",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // 🔹 Back to Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const TranslatedText(
                          "Remember your password? ",
                          style: TextStyle(color: Colors.white70),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const LoginPage()),
                          ),
                          child: const TranslatedText(
                            "Log In",
                            style: TextStyle(
                              color: Color(0xffCEA52F),
                              fontWeight: FontWeight.bold,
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
      ),
    );
  }

  // 🔹 Common TextField Widget
  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    required bool obscureText,
    Widget? suffixIcon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white10,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.lock, color: Colors.white70),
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
    );
  }
}
