import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';

import '../main.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _errorMessage = AppTranslations.translate(languageNotifier.value, 'error_all_fields'));
      return;
    }
    if (!email.contains('@')) {
      setState(() => _errorMessage = AppTranslations.translate(languageNotifier.value, 'error_invalid_email'));
      return;
    }
    if (password.length < 6) {
      setState(
          () => _errorMessage = AppTranslations.translate(languageNotifier.value, 'error_password_min'));
      return;
    }
    if (password != confirm) {
      setState(() => _errorMessage = AppTranslations.translate(languageNotifier.value, 'error_password_mismatch'));
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(
          registeredEmail: email,
          registeredPassword: password,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            final isDark = currentTheme == ThemeMode.dark;
            final bgColor =
                isDark ? const Color(0xFF0B0E14) : const Color(0xFFF4F6F9);
            final cardColor = isDark ? const Color(0xFF151922) : Colors.white;
            final textColor =
                isDark ? Colors.white : const Color(0xFF1A1D24);
            final subTextColor =
                isDark ? Colors.grey[400]! : const Color(0xFF6C727F);
            final inputFill =
                isDark ? const Color(0xFF1C2333) : const Color(0xFFF0F2F5);
            final borderColor =
                isDark ? Colors.white12 : Colors.grey.shade300;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                iconTheme: IconThemeData(color: textColor),
              ),
              body: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    children: [
                      // Logo & Judul
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color:
                              Colors.deepOrangeAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.person_add_rounded,
                            size: 40, color: Colors.deepOrangeAccent),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        AppTranslations.translate(currentLang, 'register_title'),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrangeAccent,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppTranslations.translate(currentLang, 'register_subtitle'),
                        style: TextStyle(color: subTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 28),

                      // Card Form
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.12),
                                      blurRadius: 20,
                                      spreadRadius: 2)
                                ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_errorMessage.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.redAccent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: Colors.redAccent
                                          .withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: Colors.redAccent, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(_errorMessage,
                                          style: const TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ),

                            _buildLabel(AppTranslations.translate(currentLang, 'email'), subTextColor),
                            const SizedBox(height: 8),
                            _buildTextField(
                              ctrl: _emailController,
                              hint: AppTranslations.translate(currentLang, 'email_hint'),
                              icon: Icons.email_outlined,
                              textColor: textColor,
                              subTextColor: subTextColor,
                              inputFill: inputFill,
                              borderColor: borderColor,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),

                            _buildLabel(AppTranslations.translate(currentLang, 'password'), subTextColor),
                            const SizedBox(height: 8),
                            _buildTextField(
                              ctrl: _passwordController,
                              hint: AppTranslations.translate(currentLang, 'password_register_hint'),
                              icon: Icons.lock_outline,
                              textColor: textColor,
                              subTextColor: subTextColor,
                              inputFill: inputFill,
                              borderColor: borderColor,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: subTextColor,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            const SizedBox(height: 16),

                            _buildLabel(AppTranslations.translate(currentLang, 'confirm_password'), subTextColor),
                            const SizedBox(height: 8),
                            _buildTextField(
                              ctrl: _confirmPasswordController,
                              hint: AppTranslations.translate(currentLang, 'confirm_password_hint'),
                              icon: Icons.lock_outline,
                              textColor: textColor,
                              subTextColor: subTextColor,
                              inputFill: inputFill,
                              borderColor: borderColor,
                              obscureText: _obscureConfirm,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: subTextColor,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                            const SizedBox(height: 24),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrangeAccent,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  elevation: 0,
                                ),
                                onPressed: _handleRegister,
                                child: Text(
                                  AppTranslations.translate(currentLang, 'register_now'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: RichText(
                          text: TextSpan(
                            text: AppTranslations.translate(currentLang, 'already_have_account'),
                            style: TextStyle(color: subTextColor, fontSize: 14),
                            children: [
                              TextSpan(
                                text: AppTranslations.translate(currentLang, 'login'),
                                style: const TextStyle(
                                  color: Colors.deepOrangeAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Text(text,
        style: TextStyle(
            color: color, fontSize: 13, fontWeight: FontWeight.w600));
  }

  Widget _buildTextField({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    required Color textColor,
    required Color subTextColor,
    required Color inputFill,
    required Color borderColor,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscureText,
      style: TextStyle(color: textColor, fontSize: 15),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: inputFill,
        hintText: hint,
        hintStyle: TextStyle(
            color: subTextColor.withValues(alpha: 0.6), fontSize: 14),
        prefixIcon:
            Icon(icon, color: Colors.deepOrangeAccent, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Colors.deepOrangeAccent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }
}
