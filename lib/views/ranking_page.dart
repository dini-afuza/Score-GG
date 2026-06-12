import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../main.dart';

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBgColor = isDark
        ? const Color(0xFF0B0E14)
        : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF151922) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            backgroundColor: scaffoldBgColor,
            appBar: AppBar(
              title: Text(
                AppTranslations.translate(currentLang, 'leaderboard_ranking'),
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              backgroundColor: cardColor,
              foregroundColor: textColor,
              elevation: 0,
              bottom: TabBar(
                isScrollable: true,
                labelColor: Colors.deepOrangeAccent,
                unselectedLabelColor: subTextColor,
                indicatorColor: Colors.deepOrangeAccent,
                tabs: const [
                  Tab(text: 'Mobile Legends'),
                  Tab(text: 'Valorant'),
                  Tab(text: 'PUBG Mobile'),
                  Tab(text: 'Dota 2'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildRankingList(
                  context,
                  _mlbbRankings,
                  cardColor,
                  textColor,
                  subTextColor,
                  currentLang,
                ),
                _buildRankingList(
                  context,
                  _valorantRankings,
                  cardColor,
                  textColor,
                  subTextColor,
                  currentLang,
                ),
                _buildRankingList(
                  context,
                  _pubgRankings,
                  cardColor,
                  textColor,
                  subTextColor,
                  currentLang,
                ),
                _buildRankingList(
                  context,
                  _dotaRankings,
                  cardColor,
                  textColor,
                  subTextColor,
                  currentLang,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRankingList(
    BuildContext context,
    List<Map<String, dynamic>> rankings,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    String currentLang,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rankings.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Header Row
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    AppTranslations.translate(currentLang, 'rank'),
                    style: TextStyle(
                      color: subTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    AppTranslations.translate(currentLang, 'team_name'),
                    style: TextStyle(
                      color: subTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    AppTranslations.translate(currentLang, 'win_loss'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    AppTranslations.translate(currentLang, 'points'),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: subTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final team = rankings[index - 1];
        final int rank = team['rank'];
        final String name = team['name'];
        final String record = team['record'];
        final int points = team['points'];
        final String logoUrl = team['logo'] ?? '';

        Color rankColor = textColor;
        if (rank == 1) rankColor = Colors.amber;
        if (rank == 2) rankColor = Colors.grey[400]!;
        if (rank == 3) rankColor = Colors.brown[300]!;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
          ),
          child: Row(
            children: [
              // Rank number
              SizedBox(
                width: 40,
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    color: rankColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              // Team Logo / Placeholder Icon
              Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: logoUrl.isNotEmpty
                    ? Image.network(
                        logoUrl,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.sports_esports,
                              color: Colors.deepOrangeAccent,
                              size: 18,
                            ),
                      )
                    : const Icon(
                        Icons.sports_esports,
                        color: Colors.deepOrangeAccent,
                        size: 18,
                      ),
              ),
              // Team name
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              // Win Loss Record
              SizedBox(
                width: 60,
                child: Text(
                  record,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subTextColor, fontSize: 13),
                ),
              ),
              // Points
              SizedBox(
                width: 70,
                child: Text(
                  '$points ${AppTranslations.translate(currentLang, 'pts_abbr')}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Colors.deepOrangeAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Mock data for game rankings
  static final List<Map<String, dynamic>> _mlbbRankings = [
    {
      "rank": 1,
      "name": "RRQ Hoshi",
      "record": "14-2",
      "points": 28,
      "logo": "",
    },
    {
      "rank": 2,
      "name": "ONIC Esports",
      "record": "12-4",
      "points": 24,
      "logo": "",
    },
    {
      "rank": 3,
      "name": "Team Liquid ID",
      "record": "11-5",
      "points": 22,
      "logo": "",
    },
    {
      "rank": 4,
      "name": "Bigetron Alpha",
      "record": "9-7",
      "points": 18,
      "logo": "",
    },
    {
      "rank": 5,
      "name": "EVOS Glory",
      "record": "8-8",
      "points": 16,
      "logo": "",
    },
    {"rank": 6, "name": "Geek Fam", "record": "6-10", "points": 12, "logo": ""},
    {
      "rank": 7,
      "name": "Alter Ego",
      "record": "5-11",
      "points": 10,
      "logo": "",
    },
    {
      "rank": 8,
      "name": "Rebellion Esports",
      "record": "3-13",
      "points": 6,
      "logo": "",
    },
  ];

  static final List<Map<String, dynamic>> _valorantRankings = [
    {
      "rank": 1,
      "name": "Sentinels",
      "record": "16-1",
      "points": 320,
      "logo": "",
    },
    {"rank": 2, "name": "Fnatic", "record": "14-3", "points": 280, "logo": ""},
    {
      "rank": 3,
      "name": "Paper Rex",
      "record": "13-4",
      "points": 260,
      "logo": "",
    },
    {
      "rank": 4,
      "name": "Gen.G Esports",
      "record": "11-6",
      "points": 220,
      "logo": "",
    },
    {"rank": 5, "name": "DRX", "record": "10-7", "points": 200, "logo": ""},
    {
      "rank": 6,
      "name": "Team Heretics",
      "record": "9-8",
      "points": 180,
      "logo": "",
    },
    {
      "rank": 7,
      "name": "EDward Gaming",
      "record": "8-9",
      "points": 160,
      "logo": "",
    },
  ];

  static final List<Map<String, dynamic>> _pubgRankings = [
    {
      "rank": 1,
      "name": "Nova Esports",
      "record": "145 kills",
      "points": 210,
      "logo": "",
    },
    {
      "rank": 2,
      "name": "Bigetron RA",
      "record": "132 kills",
      "points": 195,
      "logo": "",
    },
    {
      "rank": 3,
      "name": "Vampire Esports",
      "record": "128 kills",
      "points": 180,
      "logo": "",
    },
    {
      "rank": 4,
      "name": "Alpha7 Esports",
      "record": "120 kills",
      "points": 172,
      "logo": "",
    },
    {
      "rank": 5,
      "name": "Reject",
      "record": "115 kills",
      "points": 160,
      "logo": "",
    },
    {
      "rank": 6,
      "name": "TALON Esports",
      "record": "98 kills",
      "points": 140,
      "logo": "",
    },
  ];

  static final List<Map<String, dynamic>> _dotaRankings = [
    {
      "rank": 1,
      "name": "Team Spirit",
      "record": "28-4",
      "points": 1250,
      "logo": "",
    },
    {
      "rank": 2,
      "name": "Gaimin Gladiators",
      "record": "26-6",
      "points": 1180,
      "logo": "",
    },
    {
      "rank": 3,
      "name": "Team Liquid",
      "record": "24-8",
      "points": 1120,
      "logo": "",
    },
    {
      "rank": 4,
      "name": "LGD Gaming",
      "record": "20-12",
      "points": 950,
      "logo": "",
    },
    {
      "rank": 5,
      "name": "Azure Ray",
      "record": "18-14",
      "points": 880,
      "logo": "",
    },
    {
      "rank": 6,
      "name": "Team Falcons",
      "record": "16-16",
      "points": 800,
      "logo": "",
    },
  ];
}
