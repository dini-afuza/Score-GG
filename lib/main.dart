import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/preference_handler.dart';
import 'package:flutter_project_scoregg/views/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

// 1. Deklarasi global themeNotifier & languageNotifier agar bisa di-import oleh settings_page.dart
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<String> languageNotifier = ValueNotifier('id');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await initializeDateFormatting('en_US', null);
  await initializeDateFormatting('ja_JP', null);
  await PreferenceHandler.init();

  // Inisialisasi tema dan bahasa dari preferensi tersimpan
  themeNotifier.value = PreferenceHandler.themeMode;
  languageNotifier.value = PreferenceHandler.language;

  runApp(const ScoreGGApp());
}

class ScoreGGApp extends StatelessWidget {
  const ScoreGGApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Memantau perubahan tema dan bahasa secara real-time
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, currentLang, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'ScoreGGApp',

              // Konfigurasi skema warna Light Mode (Tema Terang)
              theme: ThemeData(
                brightness: Brightness.light,
                scaffoldBackgroundColor: Colors.white,
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
              ),

              // Konfigurasi skema warna Dark Mode (Tema Gelap)
              darkTheme: ThemeData(
                brightness: Brightness.dark,
                scaffoldBackgroundColor: const Color(0xFF0B0E14),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Color(0xFF0B0E14),
                  foregroundColor: Colors.white,
                ),
              ),

              // Mengikuti status notifier aktif
              themeMode: currentTheme,
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}
