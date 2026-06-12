import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../main.dart';

class LiveScorePage extends StatelessWidget {
  const LiveScorePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data pertandingan yang sedang berlangsung (LIVE)
    final List<Map<String, dynamic>> liveMatches = [
      {
        'tournament': 'MPL Indonesia Season 17',
        'teamA': 'RRQ Hoshi',
        'teamB': 'Team Liquid',
        'scoreA': '2',
        'scoreB': '1',
        'status': 'Game 4',
      },
      {
        'tournament': 'VCT Champions 2026',
        'teamA': 'PRX',
        'teamB': 'Sentinels',
        'scoreA': '11',
        'scoreB': '9',
        'status': 'Map 2',
      },
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050A18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            elevation: 0,
            title: Text(
              AppTranslations.translate(currentLang, 'live_score'),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: liveMatches.isEmpty
              ? Center(
                  child: Text(
                    AppTranslations.translate(currentLang, 'no_live_matches_now'),
                    style: TextStyle(color: subTextColor, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: liveMatches.length,
                  itemBuilder: (context, index) {
                    final match = liveMatches[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                        border: Border.all(color: borderColor),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Card: Nama Turnamen & Badge LIVE
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  match['tournament'],
                                  style: TextStyle(
                                    color: subTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    match['status'].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Body Card: Skor & Nama Tim
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                // Tim A
                                Expanded(
                                  child: Column(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: Colors.deepOrangeAccent,
                                        child: Icon(
                                          Icons.sports_esports,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        match['teamA'],
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Area Skor Tengah
                                Row(
                                  children: [
                                    Text(
                                      match['scoreA'],
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        ':',
                                        style: TextStyle(
                                          color: Colors.deepOrangeAccent,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      match['scoreB'],
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                // Tim B
                                Expanded(
                                  child: Column(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: Colors.deepOrangeAccent,
                                        child: Icon(
                                          Icons.sports_esports,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        match['teamB'],
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
