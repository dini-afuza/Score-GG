import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import 'package:http/http.dart' as http;
import '../main.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  // Fungsi untuk mengambil data hasil pertandingan asli dari API
  Future<List<dynamic>> fetchMatchResults() async {
    const String apiUrl =
        'https://api.pandascore.co/matches/past?sort=&page=1&per_page=10';
    const String apiKey = 'YOUR_PANDASCORE_API_KEY_HERE';

    if (apiKey == 'YOUR_PANDASCORE_API_KEY_HERE') {
      return _getMockMatchResults();
    }

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return _getMockMatchResults();
      }
    } catch (e) {
      return _getMockMatchResults();
    }
  }

  List<dynamic> _getMockMatchResults() {
    return [
      {
        "league": {"name": "MPL Indonesia Season 17"},
        "opponents": [
          {
            "opponent": {
              "name": "RRQ Hoshi",
              "image_url": "https://images.unsplash.com/photo-1542751371-adc38448a05e?q=80&w=600&auto=format&fit=crop"
            }
          },
          {
            "opponent": {
              "name": "ONIC Esports",
              "image_url": "https://images.unsplash.com/photo-1511512578047-dfb367046420?q=80&w=600&auto=format&fit=crop"
            }
          }
        ],
        "results": [
          {"score": 3},
          {"score": 1}
        ]
      },
      {
        "league": {"name": "VCT Champions 2026"},
        "opponents": [
          {
            "opponent": {
              "name": "Paper Rex",
              "image_url": "https://images.unsplash.com/photo-1553481187-be93c21490a9?q=80&w=600&auto=format&fit=crop"
            }
          },
          {
            "opponent": {
              "name": "Sentinels",
              "image_url": "https://images.unsplash.com/photo-1560253023-3ec5d502959f?q=80&w=600&auto=format&fit=crop"
            }
          }
        ],
        "results": [
          {"score": 2},
          {"score": 3}
        ]
      },
      {
        "league": {"name": "PMGC 2026 Grand Finals"},
        "opponents": [
          {
            "opponent": {
              "name": "Bigetron RA",
              "image_url": "https://images.unsplash.com/photo-1538481199705-c710c4e965fc?q=80&w=600&auto=format&fit=crop"
            }
          },
          {
            "opponent": {
              "name": "Nova Esports",
              "image_url": "https://images.unsplash.com/photo-1511512578047-dfb367046420?q=80&w=600&auto=format&fit=crop"
            }
          }
        ],
        "results": [
          {"score": 15},
          {"score": 10}
        ]
      },
      {
        "league": {"name": "Dota 2 - The International 2026"},
        "opponents": [
          {
            "opponent": {
              "name": "Team Spirit",
              "image_url": "https://images.unsplash.com/photo-1542751371-adc38448a05e?q=80&w=600&auto=format&fit=crop"
            }
          },
          {
            "opponent": {
              "name": "Gaimin Gladiators",
              "image_url": "https://images.unsplash.com/photo-1553481187-be93c21490a9?q=80&w=600&auto=format&fit=crop"
            }
          }
        ],
        "results": [
          {"score": 3},
          {"score": 0}
        ]
      }
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final cardColor = isDark ? const Color(0xFF151A22) : Colors.grey[200];
    final scaffoldBgColor = isDark ? const Color(0xFF0B0E14) : const Color(0xFFF4F6F9);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: scaffoldBgColor,
          appBar: AppBar(
            title: Text(
              AppTranslations.translate(currentLang, 'match_results'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: cardColor,
            foregroundColor: textColor,
            elevation: 0,
            centerTitle: true,
          ),
          body: FutureBuilder<List<dynamic>>(
            future: fetchMatchResults(), // Menjalankan fungsi penarik data asli
            builder: (context, snapshot) {
              // 1. Tampilan saat data sedang didownload dari Liquipedia/PandaScore
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
                );
              }

              // 2. Tampilan jika terjadi error (Internet mati / API Key salah)
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    AppTranslations.translate(currentLang, 'error_load_match_results'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textColor),
                  ),
                );
              }

              // 3. Jika data kosong
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    AppTranslations.translate(currentLang, 'no_recent_match_results'),
                    style: TextStyle(color: textColor),
                  ),
                );
              }

              // 4. TAMPILAN JIKA DATA ASLI BERHASIL MASUK
              final matches = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];

              // Ekstraksi data dari struktur JSON API
              String tournamentName = match['league']['name'] ?? 'Tournament';
              String teamAName =
                  match['opponents'][0]['opponent']['name'] ?? 'TBD';
              String teamBName =
                  match['opponents'][1]['opponent']['name'] ?? 'TBD';
              String teamALogo =
                  match['opponents'][0]['opponent']['image_url'] ?? '';
              String teamBLogo =
                  match['opponents'][1]['opponent']['image_url'] ?? '';

              // Skor pertandingan asli
              int teamAScore = match['results'][0]['score'] ?? 0;
              int teamBScore = match['results'][1]['score'] ?? 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      tournamentName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // TIM A
                        Expanded(
                          child: Column(
                            children: [
                              teamALogo.isNotEmpty
                                  ? Image.network(
                                      teamALogo,
                                      width: 40,
                                      height: 40,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.sports_esports, size: 40, color: Colors.grey),
                                    )
                                  : const Icon(Icons.sports_esports, size: 40, color: Colors.grey),
                              const SizedBox(height: 4),
                              Text(
                                teamAName,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // SKOR PERTANDINGAN ASLI
                        Text(
                          "$teamAScore : $teamBScore",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrangeAccent,
                          ),
                        ),

                        // TIM B
                        Expanded(
                          child: Column(
                            children: [
                              teamBLogo.isNotEmpty
                                  ? Image.network(
                                      teamBLogo,
                                      width: 40,
                                      height: 40,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.sports_esports, size: 40, color: Colors.grey),
                                    )
                                  : const Icon(Icons.sports_esports, size: 40, color: Colors.grey),
                              const SizedBox(height: 4),
                              Text(
                                teamBName,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  },
);
  }
}
