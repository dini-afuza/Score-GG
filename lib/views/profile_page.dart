import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/preference_handler.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import 'package:flutter_project_scoregg/views/edit_profile_page.dart';
import 'package:flutter_project_scoregg/views/login_page.dart';

import '../main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Data profil yang bisa diperbarui
  ProfileData _profileData = ProfileData.defaults;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await ProfileData.load();
    if (mounted) setState(() => _profileData = data);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showLogoutDialog(
    BuildContext context,
    String currentLang,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        final dialogBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
        final textCol = isDark ? Colors.white : const Color(0xFF1A1D24);
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.logout, color: Colors.redAccent, size: 22),
              const SizedBox(width: 10),
              Text(
                AppTranslations.translate(currentLang, 'log_out'),
                style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            AppTranslations.translate(currentLang, 'logout_confirm_body'),
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                AppTranslations.translate(currentLang, 'cancel'),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: () async {
                await PreferenceHandler.logOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              child: Text(
                AppTranslations.translate(currentLang, 'logout_confirm_btn'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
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

            final bgColor = isDark
                ? const Color(0xFF0B0E14)
                : const Color(0xFFF4F6F9);
            final cardColor = isDark ? const Color(0xFF151922) : Colors.white;
            final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
            final subTextColor = isDark
                ? Colors.grey[400]!
                : const Color(0xFF6C727F);

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                iconTheme: IconThemeData(color: textColor),
                title: Text(
                  AppTranslations.translate(currentLang, 'my_profile'),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              body: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        // ── HEADER GRADIENT CARD ──────────────────────────
                        _buildHeaderCard(isDark, currentLang, textColor),

                        const SizedBox(height: 20),

                        // ── STATISTIK PENGGUNA ────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildStatsGrid(
                            isDark,
                            cardColor,
                            textColor,
                            subTextColor,
                            currentLang,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── INFO AKUN ─────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildInfoCard(
                            isDark,
                            cardColor,
                            textColor,
                            subTextColor,
                            currentLang,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── GAME FAVORIT ──────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildFavoriteGamesCard(
                            isDark,
                            cardColor,
                            textColor,
                            subTextColor,
                            currentLang,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── TOMBOL AKSI ───────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: _buildActionButtons(
                            context,
                            isDark,
                            currentLang,
                            textColor,
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── WIDGET: Header Gradient Card ──────────────────────────────────────────
  Widget _buildHeaderCard(bool isDark, String currentLang, Color textColor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF1E293B),
                  const Color(0xFF7C3AED),
                  const Color(0xFFFF6B00),
                ]
              : [const Color(0xFF6366F1), const Color(0xFFFF8533)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrangeAccent.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white38, width: 2),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 55,
                  color: Colors.white,
                ),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.check, size: 14, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Nama
          Text(
            _profileData.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),

          // Email
          Text(
            _profileData.email,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 14),

          // Badge premium
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.workspace_premium,
                  color: Colors.amber,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  AppTranslations.translate(currentLang, 'premium_member'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── WIDGET: Stats Grid ────────────────────────────────────────────────────
  Widget _buildStatsGrid(
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    String currentLang,
  ) {
    final List<Map<String, dynamic>> statsData = [
      {
        'value': '12',
        'label': AppTranslations.translate(currentLang, 'tournaments'),
        'icon': Icons.emoji_events,
        'color': Colors.deepOrangeAccent,
      },
      {
        'value': '4',
        'label': AppTranslations.translate(currentLang, 'fav_teams'),
        'icon': Icons.star_rounded,
        'color': Colors.amber,
      },
      {
        'value': '87',
        'label': AppTranslations.translate(currentLang, 'news_read'),
        'icon': Icons.newspaper,
        'color': Colors.cyanAccent,
      },
      {
        'value': '365',
        'label': AppTranslations.translate(currentLang, 'active_days'),
        'icon': Icons.calendar_today,
        'color': Colors.purpleAccent,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: statsData.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (context, i) {
        final stat = statsData[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (stat['color'] as Color).withValues(alpha: 0.2),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (stat['color'] as Color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  stat['icon'] as IconData,
                  color: stat['color'] as Color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    stat['value'] as String,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    stat['label'] as String,
                    style: TextStyle(color: subTextColor, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ── WIDGET: Info Akun ─────────────────────────────────────────────────────
  Widget _buildInfoCard(
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    String currentLang,
  ) {
    final infoItems = [
      {
        'icon': Icons.person_outline,
        'label': AppTranslations.translate(currentLang, 'username'),
        'value': _profileData.username,
      },
      {
        'icon': Icons.email_outlined,
        'label': AppTranslations.translate(currentLang, 'email'),
        'value': _profileData.email,
      },
      {
        'icon': Icons.phone_outlined,
        'label': AppTranslations.translate(currentLang, 'phone_number'),
        'value': _profileData.phone,
      },
      {
        'icon': Icons.location_on_outlined,
        'label': AppTranslations.translate(currentLang, 'location'),
        'value': _profileData.location,
      },
      {
        'icon': Icons.info_outline,
        'label': AppTranslations.translate(currentLang, 'bio'),
        'value': _profileData.bio,
      },
    ];

    final sectionTitle = AppTranslations.translate(currentLang, 'account_info');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(sectionTitle),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: List.generate(infoItems.length, (i) {
              final item = infoItems[i];
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: Colors.deepOrangeAccent,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      item['label'] as String,
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                    subtitle: Text(
                      item['value'] as String,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: textColor.withValues(alpha: 0.25),
                    ),
                  ),
                  if (i < infoItems.length - 1)
                    Divider(
                      height: 1,
                      color: textColor.withValues(alpha: 0.06),
                      indent: 16,
                      endIndent: 16,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  // ── WIDGET: Game Favorit ──────────────────────────────────────────────────
  Widget _buildFavoriteGamesCard(
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    String currentLang,
  ) {
    final games = [
      {
        'name': 'Mobile Legends',
        'icon': Icons.sports_esports,
        'color': const Color(0xFF3B82F6),
      },
      {
        'name': 'Valorant',
        'icon': Icons.sports_esports,
        'color': const Color(0xFFEF4444),
      },
      {
        'name': 'PUBG Mobile',
        'icon': Icons.sports_esports,
        'color': const Color(0xFFF59E0B),
      },
    ];

    final sectionTitle = AppTranslations.translate(
      currentLang,
      'favorite_games',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(sectionTitle),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: games.map((g) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (g['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (g['color'] as Color).withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      g['icon'] as IconData,
                      color: g['color'] as Color,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      g['name'] as String,
                      style: TextStyle(
                        color: g['color'] as Color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── WIDGET: Action Buttons ────────────────────────────────────────────────
  Widget _buildActionButtons(
    BuildContext context,
    bool isDark,
    String currentLang,
    Color textColor,
  ) {
    final editLabel = AppTranslations.translate(currentLang, 'edit_profile');

    return Column(
      children: [
        // Tombol Edit Profil
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
            label: Text(
              editLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            onPressed: () async {
              final updated = await Navigator.push<ProfileData>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EditProfilePage(initialData: _profileData),
                ),
              );
              if (updated != null && mounted) {
                setState(() => _profileData = updated);
              }
            },
          ),
        ),
        const SizedBox(height: 12),

        // Tombol Logout
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.redAccent, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
            label: Text(
              AppTranslations.translate(currentLang, 'log_out'),
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            onPressed: () => _showLogoutDialog(context, currentLang, isDark),
          ),
        ),
      ],
    );
  }

  // ── WIDGET: Section Title ─────────────────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: Colors.deepOrangeAccent,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }
}
