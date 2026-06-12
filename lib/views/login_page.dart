import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/extension/navigator.dart';
import 'package:flutter_project_scoregg/preference_handler.dart';
import 'package:flutter_project_scoregg/translation_helper.dart'; // Import Helper Terjemahan Anda
import 'package:flutter_project_scoregg/views/forgot_password_page.dart';

import '../main.dart';
import '../widgets/custom_social_button.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final String? registeredEmail;
  final String? registeredPassword;
  const LoginPage({super.key, this.registeredEmail, this.registeredPassword});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = "";
  bool _obscurePassword = true;

  String validEmail = "admin@score.gg";
  String validPassword = "p37799";

  @override
  void initState() {
    super.initState();
    if (widget.registeredEmail != null && widget.registeredPassword != null) {
      validEmail = widget.registeredEmail!;
      validPassword = widget.registeredPassword!;
      _emailController.text = validEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_emailController.text.trim() == validEmail &&
        _passwordController.text.trim() == validPassword) {
      await PreferenceHandler.setLogin(true);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      setState(() {
        // Mengambil pesan error dinamis berdasarkan bahasa aktif
        _errorMessage = AppTranslations.translate(languageNotifier.value, 'login_error');
      });
    }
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
            final bgColor = isDark
                ? const Color(0xFF0B0E14)
                : const Color(0xFFF4F6F9);
            final cardColor = isDark ? const Color(0xFF151922) : Colors.white;
            final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
            final subTextColor = isDark
                ? Colors.grey[400]!
                : const Color(0xFF6C727F);
            final inputFill = isDark
                ? const Color(0xFF1C2333)
                : const Color(0xFFF0F2F5);
            final borderColor = isDark ? Colors.white12 : Colors.grey.shade300;

            return Scaffold(
              backgroundColor: bgColor,
              body: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    children: [
                      // Logo & Judul
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.deepOrangeAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.sports_esports,
                          size: 46,
                          color: Colors.deepOrangeAccent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "SCORE-GG",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrangeAccent,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppTranslations.translate(currentLang, 'welcome_back'),
                        style: TextStyle(color: subTextColor, fontSize: 14),
                      ),
                      const SizedBox(height: 32),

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
                                    spreadRadius: 2,
                                  ),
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
                                  color: Colors.redAccent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.redAccent.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage,
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Email Field
                            Text(
                              AppTranslations.translate(currentLang, 'email'),
                              style: TextStyle(
                                color: subTextColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _emailController,
                              style: TextStyle(color: textColor, fontSize: 15),
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: inputFill,
                                hintText: AppTranslations.translate(
                                  currentLang,
                                  'email_hint',
                                ),
                                hintStyle: TextStyle(
                                  color: subTextColor.withValues(alpha: 0.6),
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.email_outlined,
                                  color: Colors.deepOrangeAccent,
                                  size: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: borderColor,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.deepOrangeAccent,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Password Field
                            Text(
                              AppTranslations.translate(currentLang, 'password'),
                              style: TextStyle(
                                color: subTextColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: TextStyle(color: textColor, fontSize: 15),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: inputFill,
                                hintText: AppTranslations.translate(
                                  currentLang,
                                  'password_hint',
                                ),
                                hintStyle: TextStyle(
                                  color: subTextColor.withValues(alpha: 0.6),
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: Colors.deepOrangeAccent,
                                  size: 20,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: subTextColor,
                                    size: 20,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: borderColor,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.deepOrangeAccent,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
                                ),
                              ),
                            ),

                            // Forgot Password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  context.push(const ForgotPasswordPage());
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  AppTranslations.translate(
                                    currentLang,
                                    'forgot_password',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.deepOrangeAccent,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Tombol Login
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrangeAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: _handleLogin,
                                child: Text(
                                  AppTranslations.translate(currentLang, 'login'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Divider "atau lanjutkan dengan"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: isDark ? Colors.white12 : Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Text(
                              AppTranslations.translate(
                                currentLang,
                                'or_continue_with',
                              ),
                              style: TextStyle(
                                color: subTextColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: isDark ? Colors.white12 : Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Social Buttons
                      CustomSocialButton(
                        imagePath: 'assets/images/Google.png',
                        label: AppTranslations.translate(
                          currentLang,
                          'continue_google',
                        ),
                        color: cardColor,
                        textColor: textColor,
                        onTap: () => debugPrint('Login via Google dipicu'),
                      ),
                      const SizedBox(height: 12),
                      CustomSocialButton(
                        icon: Icons.discord,
                        label: AppTranslations.translate(
                          currentLang,
                          'continue_discord',
                        ),
                        color: const Color(0xFF5865F2),
                        textColor: Colors.white,
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),

                      // Register Link
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterPage(),
                            ),
                          );
                        },
                        child: RichText(
                          text: TextSpan(
                            text: AppTranslations.translate(
                              currentLang,
                              'new_user',
                            ),
                            style: TextStyle(color: subTextColor, fontSize: 14),
                            children: [
                              TextSpan(
                                text: AppTranslations.translate(
                                  currentLang,
                                  'create_account',
                                ),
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
}
