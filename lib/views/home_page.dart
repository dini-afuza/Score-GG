import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/preference_handler.dart';
import 'package:flutter_project_scoregg/translation_helper.dart'; // Import Helper Translasi
import 'package:flutter_project_scoregg/views/livescore_page.dart';
import 'package:flutter_project_scoregg/views/notification_page.dart';
import 'package:flutter_project_scoregg/views/profile_page.dart';
import 'package:flutter_project_scoregg/views/ranking_page.dart';
import 'package:flutter_project_scoregg/views/results_page.dart';
import 'package:flutter_project_scoregg/views/settings_page.dart';

import '../main.dart'; // IMPORT WAJIB: Untuk membaca themeNotifier dan languageNotifier global
import '../widgets/menu_item.dart';
import 'favorite_page.dart';
import 'live_calendar_page.dart';
import 'live_streaming_page.dart';
import 'login_page.dart';
import 'news_page.dart';
import 'tournament_page.dart';
import 'team_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const _HomeDashboardContent(),
    const TournamentPage(isTab: true),
    const FavoritePage(),
    const SizedBox.shrink(),
  ];

  // Dialog Logout yang adaptif terhadap bahasa dan tema global
  void _showLogoutDialog(
    BuildContext context,
    String currentLang,
    bool isDarkMode,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final dialogBgColor = isDarkMode
            ? const Color(0xFF1F2937)
            : Colors.white;
        final textColor = isDarkMode ? Colors.white : Colors.black;

        return AlertDialog(
          backgroundColor: dialogBgColor,
          title: Text(
            AppTranslations.translate(currentLang, 'log_out'),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: Text(
            currentLang == 'id'
                ? "Apakah Anda yakin ingin keluar dari SCORE-GG?"
                : currentLang == 'ja'
                ? "SCORE-GGからログアウトしてもよろしいですか？"
                : "Are you sure you want to logout from SCORE-GG?",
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
                    : "Logout",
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
    // Memantau perubahan tema dan bahasa secara global di tingkat Root
    return ValueListenableBuilder(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return ValueListenableBuilder(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            final isDarkMode = currentTheme == ThemeMode.dark;

            // Variabel Skema Warna Reaktif
            final bgColor = isDarkMode
                ? const Color(0xFF050B18)
                : const Color(0xFFF4F6F9);
            final cardColor = isDarkMode
                ? const Color(0xFF151922)
                : Colors.white;
            final textColor = isDarkMode
                ? Colors.white
                : const Color(0xFF1A1D24);
            final navBarColor = isDarkMode
                ? const Color(0xFF111827)
                : Colors.white;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                iconTheme: IconThemeData(color: textColor),
                leading: Builder(
                  builder: (context) => IconButton(
                    icon: Icon(Icons.menu, color: textColor),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.sports_esports, color: Colors.deepOrangeAccent),
                    SizedBox(width: 8),
                    Text(
                      "SCORE-GG",
                      style: TextStyle(
                        color: Colors.deepOrangeAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: Icon(Icons.search, color: textColor),
                    onPressed: () {
                      showSearch(
                        context: context,
                        delegate: EsportsSearchDelegate(),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              // DRAWER SIDE NAVIGATION (Mendukung Dark Mode & Translate)
              drawer: Drawer(
                backgroundColor: bgColor,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.deepOrangeAccent.withValues(
                                    alpha: 0.5,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.person,
                                size: 30,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Muhammad Dini Afuza",
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    AppTranslations.translate(
                                      currentLang,
                                      'premium_member',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      const SizedBox(height: 10),

                      // List Menu Drawer
                      ListTile(
                        leading: Icon(Icons.home, color: textColor),
                        title: Text(
                          AppTranslations.translate(currentLang, 'home'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        selected: _selectedIndex == 0,
                        selectedColor: Colors.deepOrangeAccent,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _selectedIndex = 0);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.emoji_events, color: textColor),
                        title: Text(
                          AppTranslations.translate(currentLang, 'tournament'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        selected: _selectedIndex == 1,
                        selectedColor: Colors.deepOrangeAccent,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _selectedIndex = 1);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.star, color: textColor),
                        title: Text(
                          AppTranslations.translate(currentLang, 'favourite'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        selected: _selectedIndex == 2,
                        selectedColor: Colors.deepOrangeAccent,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _selectedIndex = 2);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.people_outline, color: textColor),
                        title: Text(
                          AppTranslations.translate(currentLang, 'esports_teams_title'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TeamPage(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.person_outline, color: textColor),
                        title: Text(
                          currentLang == 'id'
                              ? "Lihat Profil"
                              : currentLang == 'ja'
                              ? "プロフィールを見る"
                              : "See Profile",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfilePage(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.newspaper, color: textColor),
                        title: Text(
                          currentLang == 'id'
                              ? "Berita"
                              : currentLang == 'ja'
                              ? "ニュース"
                              : "News",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NewsPage(),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      const Divider(color: Colors.white10, height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.logout,
                          color: Colors.redAccent,
                        ),
                        title: Text(
                          AppTranslations.translate(currentLang, 'log_out'),
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _showLogoutDialog(context, currentLang, isDarkMode);
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              body: _pages[_selectedIndex],

              // BOTTOM NAVIGATION BAR (Mendukung Dark/Light & Translate)
              bottomNavigationBar: BottomNavigationBar(
                backgroundColor: navBarColor,
                selectedItemColor: Colors.deepOrangeAccent,
                unselectedItemColor: Colors.grey,
                currentIndex: _selectedIndex,
                type: BottomNavigationBarType.fixed,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home),
                    label: AppTranslations.translate(currentLang, 'home'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.emoji_events),
                    label: AppTranslations.translate(currentLang, 'tournament'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.star),
                    label: AppTranslations.translate(currentLang, 'favourite'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.person),
                    label: currentLang == 'id'
                        ? "Akun"
                        : currentLang == 'ja'
                        ? "アカウント"
                        : "Account",
                  ),
                ],
                onTap: (index) {
                  if (index == 3) {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: cardColor,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (context) {
                        return SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 10),
                              Container(
                                width: 40,
                                height:
                                    40, // Diperbaiki dari 4 menjadi tinggi kotak proporsional atau hilangkan tingginya jika baris sentuh
                                decoration: BoxDecoration(
                                  color: Colors.grey[600],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 10),
                              ListTile(
                                leading: Icon(
                                  Icons.person_outline,
                                  color: textColor,
                                ),
                                title: Text(
                                  currentLang == 'id'
                                      ? "Lihat Profil"
                                      : currentLang == 'ja'
                                      ? "プロフィールを見る"
                                      : "See Profile",
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProfilePage(),
                                    ),
                                  );
                                },
                              ),
                              const Divider(color: Colors.white10, height: 1),
                              ListTile(
                                leading: const Icon(
                                  Icons.logout,
                                  color: Colors.redAccent,
                                ),
                                title: Text(
                                  AppTranslations.translate(
                                    currentLang,
                                    'log_out',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.pop(context);
                                  _showLogoutDialog(
                                    context,
                                    currentLang,
                                    isDarkMode,
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        );
                      },
                    );
                  } else {
                    setState(() => _selectedIndex = index);
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}

// DASHBOARD CONTENT REAKTIF
class _HomeDashboardContent extends StatelessWidget {
  const _HomeDashboardContent();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return ValueListenableBuilder(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            final isDarkMode = currentTheme == ThemeMode.dark;
            final textColor = isDarkMode
                ? Colors.white
                : const Color(0xFF1A1D24);
            final cardColor = isDarkMode
                ? const Color(0xFF1F2937)
                : Colors.white;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PROFILE CARD GRADIENT
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDarkMode
                              ? [
                                  const Color(0xFF1E293B),
                                  const Color(0xFFFF6B00),
                                ]
                              : [
                                  const Color(0xFF3B82F6),
                                  const Color(0xFFFF8533),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Muhammad Dini Afuza",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  AppTranslations.translate(
                                    currentLang,
                                    'premium_member',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // MENU GRID (Mengirim terjemahan dinamis ke MenuItem)
                    GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      crossAxisCount: 4,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.9,
                      children: [
                        _buildGridMenu(
                          context,
                          const LiveScorePage(),
                          Icons.live_tv,
                          AppTranslations.translate(currentLang, 'live_score'),
                        ),
                        _buildGridMenu(
                          context,
                          const TournamentPage(),
                          Icons.emoji_events,
                          AppTranslations.translate(currentLang, 'tournament'),
                        ),
                        _buildGridMenu(
                          context,
                          const LiveCalendarPage(),
                          Icons.calendar_month,
                          AppTranslations.translate(currentLang, 'schedule'),
                        ),
                        _buildGridMenu(
                          context,
                          const ResultsPage(),
                          Icons.flag,
                          AppTranslations.translate(currentLang, 'results'),
                        ),
                        _buildGridMenu(
                          context,
                          const SettingsPage(),
                          Icons.settings,
                          AppTranslations.translate(currentLang, 'settings'),
                        ),
                        _buildGridMenu(
                          context,
                          const RankingPage(),
                          Icons.bar_chart,
                          AppTranslations.translate(currentLang, 'ranking'),
                        ),
                        _buildGridMenu(
                          context,
                          const NewsPage(),
                          Icons.newspaper,
                          AppTranslations.translate(currentLang, 'news'),
                        ),
                        _buildGridMenu(
                          context,
                          const NotificationPage(),
                          Icons.notifications,
                          AppTranslations.translate(
                            currentLang,
                            'notification',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // LIST TOURNAMENT POPULER
                    Text(
                      currentLang == 'id'
                          ? "Turnamen Populer"
                          : currentLang == 'ja'
                          ? "人気トーナメント"
                          : "Popular Tournaments",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 210,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildTournamentCardRoute(
                            context,
                            "MPL Indonesia",
                            "Season 17",
                            "LIVE",
                            cardColor,
                          ),
                          _buildTournamentCardRoute(
                            context,
                            "VCT Champions",
                            "2026",
                            "LIVE",
                            cardColor,
                          ),
                          TournamentCard(
                            title: "PMGC",
                            subtitle: "2026",
                            status: "UPCOMING",
                            cardColor: cardColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGridMenu(
    BuildContext context,
    Widget targetPage,
    IconData icon,
    String title,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => targetPage),
      ),
      child: MenuItem(icon: icon, title: title),
    );
  }

  Widget _buildTournamentCardRoute(
    BuildContext context,
    String title,
    String subtitle,
    String status,
    Color cardColor,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              LiveStreamingPage(title: title, subtitle: subtitle),
        ),
      ),
      child: TournamentCard(
        title: title,
        subtitle: subtitle,
        status: status,
        cardColor: cardColor,
      ),
    );
  }
}

// TOURNAMENT CARD ADAPTIF TEMA
class TournamentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final Color cardColor;

  const TournamentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: cardColor == Colors.white
            ? [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: status == "LIVE" ? Colors.red : Colors.blueGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: cardColor == Colors.white
                      ? Colors.black87
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EsportsSearchDelegate extends SearchDelegate {
  final List<String> tournamentList = [
    "MPL Indonesia Season 17",
    "VCT Champions 2026",
    "PMGC 2026",
    "The International 2026",
    "LCK 2026 Season",
    "PMPL Indonesia",
    "Esports World Cup 2026",
  ];

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    List<String> matchQuery = tournamentList
        .where((t) => t.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const Icon(
            Icons.emoji_events,
            color: Colors.deepOrangeAccent,
          ),
          title: Text(matchQuery[index]),
          onTap: () => close(context, null),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> matchQuery = tournamentList
        .where((t) => t.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const Icon(Icons.history, color: Colors.grey),
          title: Text(matchQuery[index]),
          onTap: () {
            query = matchQuery[index];
            showResults(context);
          },
        );
      },
    );
  }
}
