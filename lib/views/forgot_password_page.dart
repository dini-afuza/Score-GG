import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../main.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  String _message = "";
  String _messageKey = "";
  bool _isSuccess = false;

  void _handleResetPassword() {
    String email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _messageKey = 'error_email_empty';
        _message = AppTranslations.translate(languageNotifier.value, 'error_email_empty');
        _isSuccess = false;
      });
    } else if (!email.contains('@')) {
      setState(() {
        _messageKey = 'error_invalid_email_format';
        _message = AppTranslations.translate(languageNotifier.value, 'error_invalid_email_format');
        _isSuccess = false;
      });
    } else {
      setState(() {
        _messageKey = 'reset_link_sent';
        _message = AppTranslations.translate(languageNotifier.value, 'reset_link_sent');
        _isSuccess = true;
      });
      _emailController.clear();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? const Color(0xFF0B0E14)
        : const Color(0xFFF4F6F9);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey[400]! : const Color(0xFF6C727F);
    final inputFill = isDark ? const Color(0xFF1C2333) : const Color(0xFFF0F2F5);
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade300;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        if (_messageKey.isNotEmpty) {
          _message = AppTranslations.translate(currentLang, _messageKey);
        }

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_reset,
                    size: 80,
                    color: Colors.deepOrangeAccent,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    AppTranslations.translate(currentLang, 'reset_password_title'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrangeAccent,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppTranslations.translate(currentLang, 'reset_password_subtitle'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: subTextColor, fontSize: 14),
                  ),
                  const SizedBox(height: 35),

                  // Notifikasi Status (Error / Sukses)
                  if (_message.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        _message,
                        style: TextStyle(
                          color: _isSuccess ? Colors.greenAccent : Colors.redAccent,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // Input Email
                  TextField(
                    controller: _emailController,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: inputFill,
                      hintText: AppTranslations.translate(currentLang, 'email_forgot_hint'),
                      hintStyle: TextStyle(color: subTextColor.withValues(alpha: 0.6)),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Colors.deepOrangeAccent,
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
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Tombol Kirim Instan
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleResetPassword,
                      icon: const Icon(Icons.send, color: Colors.white),
                      label: Text(
                        AppTranslations.translate(currentLang, 'send_reset_link'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
