import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../main.dart';

class LiveStreamingPage extends StatefulWidget {
  final String title;
  final String subtitle;

  const LiveStreamingPage({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  State<LiveStreamingPage> createState() => _LiveStreamingPageState();
}

class _LiveStreamingPageState extends State<LiveStreamingPage> {
  bool _isPlaying = true;
  int _viewerCount = 145000;
  final List<Map<String, String>> _chats = [
    {"user": "GamerGanteng", "msg": "ONIC INDO PRIDE!! 🔥🔥"},
    {"user": "SitiEsport", "msg": "RRQ Hoshi bisa comeback ini mah, tenang."},
    {"user": "WibuRunner", "msg": "Nice try game 2 tadi seru banget!"},
    {"user": "MabarKuy", "msg": "Gg banget lord nya dicuri wkwk"},
  ];

  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _chatTimer;
  Timer? _viewerTimer;
  int _activeTabIndex = 0; // 0: Chat, 1: Stats, 2: Roster

  final List<Map<String, String>> _chatPool = [
    {"user": "SanzSlayer", "msg": "Kairi lancelotnya lincah banget gila! ⚡"},
    {"user": "SkylarGacor", "msg": "Skylar golden staff build-nya OP parah"},
    {"user": "AlbertJr", "msg": "Ini draft pick RRQ solid bener sih"},
    {"user": "KiboyLoyal", "msg": "Kiboy inisiasinya ga pernah gagal!"},
    {"user": "IndoPride99", "msg": "Ayo comeback please game 3!"},
    {"user": "WibuGamer", "msg": "Woi lord-nya dapet siapa tadi?!"},
    {"user": "CoachYeb", "msg": "Draft game ini seru banget taktiknya"},
    {"user": "LemonFans", "msg": "Lemon cadangan ya guys?"},
    {"user": "MabarKuy", "msg": "Nice teamfight di area lord barusan 👍"},
    {"user": "EudoraPlayer", "msg": "One shot one kill wkwkwk"},
  ];

  @override
  void initState() {
    super.initState();
    _startSimulations();
  }

  @override
  void dispose() {
    _chatTimer?.cancel();
    _viewerTimer?.cancel();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startSimulations() {
    // Simulasi chat baru masuk setiap 1.5 detik
    _chatTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (!mounted) return;
      final random = Random();
      final chat = _chatPool[random.nextInt(_chatPool.length)];
      setState(() {
        _chats.add(chat);
        if (_chats.length > 50) {
          _chats.removeAt(0);
        }
      });
      _scrollToBottom();
    });

    // Simulasi jumlah penonton naik turun
    _viewerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      final random = Random();
      final fluctuation = random.nextInt(200) - 100;
      setState(() {
        _viewerCount += fluctuation;
      });
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _sendChatMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chats.add({"user": "me", "msg": text});
      _chatController.clear();
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final contentBgColor = isDark ? const Color(0xFF0D1527) : const Color(0xFFE5E7EB);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final viewerBadgeBg = isDark ? const Color(0xFF1F2937) : Colors.grey.shade300;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            elevation: 0,
            title: Text(
              "${widget.title} - ${widget.subtitle}",
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: IconThemeData(color: textColor),
          ),
          body: Column(
            children: [
          // LIVE STREAMING PLAYER
          GestureDetector(
            onTap: () {
              setState(() {
                _isPlaying = !_isPlaying;
              });
            },
            child: Container(
              width: double.infinity,
              height: 230,
              color: Colors.black,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background Video Simulasi
                  Opacity(
                    opacity: _isPlaying ? 0.8 : 0.3,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1542751371-adc38448a05e?q=80&w=600&auto=format&fit=crop',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),

                  // Efek Gelap jika Pause
                  if (!_isPlaying)
                    Container(color: Colors.black.withValues(alpha: 0.5)),

                  // Indikator Live & Resolusi
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            "LIVE",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "1080p60",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),

                  // Play/Pause Overlay Button
                  Center(
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_fill,
                      size: 64,
                      color: Colors.deepOrangeAccent.withValues(alpha: 0.85),
                    ),
                  ),

                  // Progress Bar Simulasi di Bagian Bawah Video
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 4,
                      color: Colors.white24,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: _isPlaying ? 0.95 : 0.7,
                        child: Container(color: Colors.deepOrangeAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // INFO TURNAMEN
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: viewerBadgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility,
                        color: subTextColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "${(_viewerCount / 1000).toStringAsFixed(1)}K",
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // TAB BAR PILIHAN (Chat, Stats, Roster)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isDark
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.08),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
              ),
              child: Row(
                children: [
                  _buildTabItem(0, AppTranslations.translate(currentLang, 'live_chat')),
                  _buildTabItem(1, AppTranslations.translate(currentLang, 'statistics')),
                  _buildTabItem(2, AppTranslations.translate(currentLang, 'roster')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // TAB CONTENT AREA
          Expanded(
            child: Container(
              color: contentBgColor,
              child: _buildTabContent(currentLang),
            ),
          ),
        ],
      ),
    );
  },
);
  }

  Widget _buildTabItem(int index, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    bool isActive = _activeTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTabIndex = index;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.deepOrangeAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : subTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(String currentLang) {
    switch (_activeTabIndex) {
      case 0:
        return _buildChatTab(currentLang);
      case 1:
        return _buildStatsTab(currentLang);
      case 2:
        return _buildRosterTab(currentLang);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildChatTab(String currentLang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final hintColor = isDark ? Colors.white24 : Colors.black26;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _chats.length,
            itemBuilder: (context, index) {
              final chat = _chats[index];
              final isMe = chat['user'] == 'me';
              final displayUser = isMe ? AppTranslations.translate(currentLang, 'you') : chat['user']!;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$displayUser: ",
                      style: TextStyle(
                        color: isMe ? Colors.deepOrangeAccent : Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        chat['msg']!,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: cardColor,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate(currentLang, 'type_chat_message'),
                    hintStyle: TextStyle(color: hintColor),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onSubmitted: (_) => _sendChatMessage(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.deepOrangeAccent),
                onPressed: _sendChatMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsTab(String currentLang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.translate(currentLang, 'live_match_stats'),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),

          // TEAM HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    radius: 12,
                    child: Text(
                      "B",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Team Blue",
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                "VS",
                style: TextStyle(
                  color: Colors.deepOrangeAccent.withValues(alpha: 0.8),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Text(
                    "Team Red",
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    radius: 12,
                    child: Text(
                      "R",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),

          // STAT 1: KILLS
          _buildStatRow(AppTranslations.translate(currentLang, 'kills'), 18, 12, Colors.blueAccent, Colors.redAccent),
          const SizedBox(height: 20),

          // STAT 2: GOLD
          _buildStatRow(
            AppTranslations.translate(currentLang, 'networth_gold'),
            45,
            41,
            Colors.blueAccent,
            Colors.redAccent,
            isGold: true,
          ),
          const SizedBox(height: 20),

          // STAT 3: TURRETS
          _buildStatRow(
            AppTranslations.translate(currentLang, 'turrets_destroyed'),
            7,
            3,
            Colors.blueAccent,
            Colors.redAccent,
          ),
          const SizedBox(height: 20),

          // STAT 4: LORD/OBJECTIVE
          _buildStatRow(
            AppTranslations.translate(currentLang, 'lord_kills'),
            2,
            1,
            Colors.blueAccent,
            Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    String label,
    int valA,
    int valB,
    Color colorA,
    Color colorB, {
    bool isGold = false,
  }) {
    double total = (valA + valB).toDouble();
    double pctA = total == 0 ? 0.5 : valA / total;

    String displayA = isGold ? "${valA}K" : "$valA";
    String displayB = isGold ? "${valB}K" : "$valB";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayA,
              style: TextStyle(color: colorA, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            Text(
              displayB,
              style: TextStyle(color: colorB, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                Expanded(
                  flex: (pctA * 100).round(),
                  child: Container(color: colorA),
                ),
                Expanded(
                  flex: ((1 - pctA) * 100).round(),
                  child: Container(color: colorB),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRosterTab(String currentLang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);

    final List<Map<String, String>> teamARoster = [
      {"name": "Sutsujin", "role": "Jungler"},
      {"name": "Skylar", "role": "Gold Laner"},
      {"name": "Clayyy", "role": "Mid Laner"},
      {"name": "Dyrennn", "role": "EXP Laner"},
      {"name": "Idok", "role": "Roamer"},
    ];

    final List<Map<String, String>> teamBRoster = [
      {"name": "Kairi", "role": "Jungler"},
      {"name": "CW", "role": "Gold Laner"},
      {"name": "Sanz", "role": "Mid Laner"},
      {"name": "Lutpii", "role": "EXP Laner"},
      {"name": "Kiboy", "role": "Roamer"},
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          AppTranslations.translate(currentLang, 'active_rosters_lineup'),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TEAM A
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TEAM A",
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...teamARoster.map(
                    (player) => _buildPlayerCard(
                      player['name']!,
                      player['role']!,
                      Colors.blueAccent.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // TEAM B
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TEAM B",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...teamBRoster.map(
                    (player) => _buildPlayerCard(
                      player['name']!,
                      player['role']!,
                      Colors.redAccent.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayerCard(String name, String role, Color bgColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Text(role, style: TextStyle(color: subTextColor, fontSize: 10)),
        ],
      ),
    );
  }
}
