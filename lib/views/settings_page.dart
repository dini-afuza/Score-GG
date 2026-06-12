import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/preference_handler.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import 'package:flutter_project_scoregg/views/login_page.dart';

import '../main.dart'; // Pastikan path ini mengarah ke lokasi main.dart Anda yang berisi themeNotifier dan languageNotifier

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Variabel lokal untuk status sakelar (Switch) Notifikasi
  bool _isMatchReminderActive = true;
  bool _isLiveScoreNotifyActive = true;
  bool _isNewsNotifyActive = false;

  // Mengambil status dark mode secara reaktif langsung dari notifier global aplikasi
  bool get _isDarkMode => themeNotifier.value == ThemeMode.dark;

  String _getLanguageName(String code) {
    switch (code) {
      case 'id':
        return 'Bahasa Indonesia';
      case 'ja':
        return '日本語 (Japanese)';
      case 'en':
      default:
        return 'English';
    }
  }

  // Dialog Pemilihan Bahasa Global
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isDark = themeNotifier.value == ThemeMode.dark;
        final dialogBgColor = isDark ? const Color(0xFF151922) : Colors.white;
        final textCol = isDark ? Colors.white : Colors.black;

        // Gunakan ValueListenableBuilder di dalam dialog agar dialog juga update secara reaktif
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            return AlertDialog(
              backgroundColor: dialogBgColor,
              title: Text(
                AppTranslations.translate(currentLang, 'select_language'),
                style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLanguageOption(
                    context,
                    'id',
                    'Bahasa Indonesia',
                    textCol,
                  ),
                  _buildLanguageOption(context, 'en', 'English', textCol),
                  _buildLanguageOption(
                    context,
                    'ja',
                    '日本語 (Japanese)',
                    textCol,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Opsi item bahasa di dalam Dialog
  Widget _buildLanguageOption(
    BuildContext context,
    String code,
    String label,
    Color textColor,
  ) {
    final isSelected = code == languageNotifier.value;

    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.deepOrangeAccent)
          : null,
      onTap: () async {
        Navigator.pop(context);
        // Mengubah value secara global, memicu ValueListenableBuilder untuk rebuild
        languageNotifier.value = code;
        await PreferenceHandler.setLanguage(code);
      },
    );
  }

  // Dialog Logout
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isDark = themeNotifier.value == ThemeMode.dark;
        final dialogBgColor = isDark ? const Color(0xFF151922) : Colors.white;
        final textCol = isDark ? Colors.white : Colors.black;
        final currentLang = languageNotifier.value;

        return AlertDialog(
          backgroundColor: dialogBgColor,
          title: Text(
            AppTranslations.translate(currentLang, 'log_out'),
            style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
          ),
          content: Text(
            currentLang == 'id'
                ? "Apakah Anda yakin ingin keluar?"
                : currentLang == 'ja'
                ? "ログアウトしてもよろしいですか？"
                : "Are you sure you want to log out?",
            style: const TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                currentLang == 'id'
                    ? "Batal"
                    : currentLang == 'ja'
                    ? "キャンセル"
                    : "Cancel",
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () async {
                await PreferenceHandler.logOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
              child: Text(
                currentLang == 'id'
                    ? "Keluar"
                    : currentLang == 'ja'
                    ? "ログアウト"
                    : "Log Out",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definisi warna dinamis berdasarkan status _isDarkMode global
    final Color bgColor = _isDarkMode
        ? const Color(0xFF0B0E14)
        : const Color(0xFFF4F6F9);
    final Color cardColor = _isDarkMode
        ? const Color(0xFF151922)
        : Colors.white;
    final Color textColor = _isDarkMode
        ? Colors.white
        : const Color(0xFF1A1D24);
    final Color subTextColor = _isDarkMode
        ? Colors.grey
        : const Color(0xFF6C727F);

    // Membungkus Scaffold dengan ValueListenableBuilder agar mendengarkan perubahan bahasa secara real-time
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: Text(
              AppTranslations.translate(currentLang, 'settings'),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            backgroundColor: cardColor,
            iconTheme: IconThemeData(color: textColor),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. BAGIAN PROFIL SINGKAT
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: _isDarkMode
                            ? Colors.grey[800]
                            : Colors.grey[300],
                        child: Icon(Icons.person, size: 35, color: textColor),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Muhammad Dini Afuza',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.deepOrangeAccent.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                AppTranslations.translate(
                                  currentLang,
                                  'premium_member',
                                ),
                                style: const TextStyle(
                                  color: Colors.deepOrangeAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit, color: subTextColor),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. KELOMPOK PENGATURAN NOTIFIKASI
                _buildSectionTitle(
                  AppTranslations.translate(
                    currentLang,
                    'notification_settings',
                  ),
                ),
                const SizedBox(height: 8),
                _buildSettingsGroup(
                  cardColor: cardColor,
                  children: [
                    _buildSwitchTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.notifications_active,
                      title: AppTranslations.translate(
                        currentLang,
                        'match_reminder',
                      ),
                      subtitle: AppTranslations.translate(
                        currentLang,
                        'match_reminder_sub',
                      ),
                      value: _isMatchReminderActive,
                      onChanged: (val) =>
                          setState(() => _isMatchReminderActive = val),
                    ),
                    _buildSwitchTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.live_tv,
                      title: AppTranslations.translate(
                        currentLang,
                        'Live Score Update', // Disesuaikan dengan key translation_helper
                      ),
                      subtitle: AppTranslations.translate(
                        currentLang,
                        'live_score_update_sub',
                      ),
                      value: _isLiveScoreNotifyActive,
                      onChanged: (val) =>
                          setState(() => _isLiveScoreNotifyActive = val),
                    ),
                    _buildSwitchTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.newspaper,
                      title: AppTranslations.translate(
                        currentLang,
                        'esports_news_alerts',
                      ),
                      subtitle: AppTranslations.translate(
                        currentLang,
                        'esports_news_alerts_sub',
                      ),
                      value: _isNewsNotifyActive,
                      onChanged: (val) =>
                          setState(() => _isNewsNotifyActive = val),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3. KELOMPOK PREFERENSI APLIKASI
                _buildSectionTitle(
                  AppTranslations.translate(currentLang, 'preferences'),
                ),
                const SizedBox(height: 8),
                _buildSettingsGroup(
                  cardColor: cardColor,
                  children: [
                    _buildSwitchTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.dark_mode,
                      title: AppTranslations.translate(
                        currentLang,
                        'dark_mode',
                      ),
                      subtitle: AppTranslations.translate(
                        currentLang,
                        'dark_mode_sub',
                      ),
                      value: _isDarkMode,
                      onChanged: (bool val) async {
                        final newMode = val ? ThemeMode.dark : ThemeMode.light;
                        await PreferenceHandler.setThemeMode(newMode);

                        setState(() {
                          themeNotifier.value = newMode;
                        });
                      },
                    ),
                    _buildNavigationTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.language,
                      title: AppTranslations.translate(currentLang, 'language'),
                      subtitle: _getLanguageName(currentLang),
                      onTap: () => _showLanguageDialog(context),
                    ),
                    _buildNavigationTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.sports_esports,
                      title: AppTranslations.translate(
                        currentLang,
                        'favorite_games',
                      ),
                      subtitle: AppTranslations.translate(
                        currentLang,
                        'favorite_games_sub',
                      ),
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4. KELOMPOK BANTUAN & TENTANG
                _buildSectionTitle(
                  AppTranslations.translate(currentLang, 'support'),
                ),
                const SizedBox(height: 8),
                _buildSettingsGroup(
                  cardColor: cardColor,
                  children: [
                    _buildNavigationTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.help_outline,
                      title: AppTranslations.translate(
                        currentLang,
                        'help_feedback',
                      ),
                      subtitle: currentLang == 'id'
                          ? "Laporkan bug atau beri saran fitur"
                          : currentLang == 'ja'
                          ? "バグ報告や機能提案"
                          : "Report bugs or suggest features",
                      onTap: () {},
                    ),
                    _buildNavigationTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.privacy_tip_outlined,
                      title: AppTranslations.translate(
                        currentLang,
                        'privacy_policy',
                      ),
                      subtitle: currentLang == 'id'
                          ? "Aturan privasi & ketentuan pengguna"
                          : currentLang == 'ja'
                          ? "個人情報保護方針と利用規約"
                          : "Privacy rules & user terms",
                      onTap: () {},
                    ),
                    _buildSimpleTile(
                      textColor: textColor,
                      subTextColor: subTextColor,
                      icon: Icons.info_outline,
                      title: AppTranslations.translate(
                        currentLang,
                        'app_version',
                      ),
                      trailingText: "v1.0.0",
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // 5. TOMBOL LOG OUT
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: Text(
                      AppTranslations.translate(currentLang, 'log_out'),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    onPressed: () => _showLogoutDialog(context),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===========================================================================
  // WIDGET HELPERS
  // ===========================================================================
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.deepOrangeAccent,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSettingsGroup({
    required List<Widget> children,
    required Color cardColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required Color textColor,
    required Color subTextColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor.withValues(alpha: 0.7)),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: subTextColor, fontSize: 12),
      ),
      trailing: Switch(
        value: value,
        activeTrackColor: Colors.deepOrangeAccent,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildNavigationTile({
    required Color textColor,
    required Color subTextColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: textColor.withValues(alpha: 0.7)),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: subTextColor, fontSize: 12),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: textColor.withValues(alpha: 0.3),
        size: 16,
      ),
    );
  }

  Widget _buildSimpleTile({
    required Color textColor,
    required Color subTextColor,
    required IconData icon,
    required String title,
    required String trailingText,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor.withValues(alpha: 0.7)),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      trailing: Text(
        trailingText,
        style: TextStyle(color: subTextColor, fontSize: 14),
      ),
    );
  }
}
