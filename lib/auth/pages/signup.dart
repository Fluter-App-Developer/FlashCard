import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:ebook_app/controllers/auth_controller.dart';
import 'package:ebook_app/controllers/language_provider.dart';
import 'login.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordHidden = true;
  bool _termsAccepted = false;
  bool _isLoading = false;
  String _selectedCountryCode = "+1";

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ Email validation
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

  // ✅ Phone validation
  String? _validatePhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return "Please enter your phone number";
    }
    final trimmed = phone.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return "Phone number should contain digits only";
    }
    if (trimmed.length < 6) {
      return "Phone number too short";
    }
    if (trimmed.length > 15) {
      return "Phone number too long";
    }
    return null;
  }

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

  // ✅ Signup logic
  Future<void> _attemptSignUp() async {
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please accept terms and conditions to proceed."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final fullPhone = '$_selectedCountryCode${_phoneController.text.trim()}';

      await AuthController.register(
        context: context,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: fullPhone,
        password: _passwordController.text.trim(),
        termsAccepted: _termsAccepted,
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
                children: [
                  Image.asset("assets/images/ebooklogo.png", height: 100),
                  const SizedBox(height: 14),

                  // 🔹 Title
                  FutureBuilder<String>(
                    future: lang.translate("Create Account"),
                    builder: (context, snapshot) => Text(
                      snapshot.data ?? "Create Account",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Full Name
                  _buildTextField(
                    controller: _nameController,
                    hint: lang.isEnglish ? "Full Name" : "Nombre Completo",
                    icon: Icons.person,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Please enter your full name";
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) {
                        return "Name should contain only letters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // 🔹 Email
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

                  // 🔹 Phone Number with country code
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CountryCodePicker(
                          onChanged: (code) {
                            setState(() =>
                                _selectedCountryCode = code.dialCode ?? "+1");
                          },
                          initialSelection: 'US',
                          showCountryOnly: false,
                          showOnlyCountryWhenClosed: false,
                          textStyle: const TextStyle(color: Colors.white),
                          dialogTextStyle:
                              const TextStyle(color: Colors.black),
                          searchDecoration: InputDecoration(
                            hintText: lang.isEnglish
                                ? "Search country"
                                : "Buscar país",
                          ),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: lang.isEnglish
                                  ? "Phone Number"
                                  : "Número de Teléfono",
                              hintStyle:
                                  const TextStyle(color: Colors.white54),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                            ),
                            validator: _validatePhone,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),

                  // 🔹 Password
                  _buildTextField(
                    controller: _passwordController,
                    hint: lang.isEnglish
                        ? "Password (min 8 chars)"
                        : "Contraseña (mínimo 8 caracteres)",
                    icon: Icons.lock,
                    obscureText: _isPasswordHidden,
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
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: 10),

                  // 🔹 Terms checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: _termsAccepted,
                        onChanged: (val) =>
                            setState(() => _termsAccepted = val ?? false),
                        checkColor: Colors.white,
                        activeColor: const Color(0xffCEA52F),
                      ),
                      Expanded(
                        child: FutureBuilder<String>(
                          future: lang.translate(
                              "By checking the box, you agree to our Terms and Conditions."),
                          builder: (context, snapshot) => Text(
                            snapshot.data ??
                                "By checking the box, you agree to our Terms and Conditions.",
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 🔹 Sign Up Button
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
                      onPressed: _isLoading ? null : _attemptSignUp,
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.black,
                            )
                          : Text(
                              lang.isEnglish
                                  ? "Sign Up >"
                                  : "Registrarse >",
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🔹 Already have account?
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        lang.isEnglish
                            ? "Already have an account? "
                            : "¿Ya tienes una cuenta? ",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginPage()),
                        ),
                        child: Text(
                          lang.isEnglish ? "Log In" : "Iniciar sesión",
                          style: const TextStyle(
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
    );
  }

  // ✅ Reusable input field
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
