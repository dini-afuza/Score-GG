import 'package:flutter/material.dart';

import '../main.dart';
import '../translation_helper.dart';
import 'live_streaming_page.dart';

class LiveCalendarPage extends StatefulWidget {
  const LiveCalendarPage({super.key});

  @override
  State<LiveCalendarPage> createState() => _LiveCalendarPageState();
}

class _LiveCalendarPageState extends State<LiveCalendarPage> {
  DateTime _selectedDate = DateTime.now();

  int _daysInMonth(DateTime date) {
    var firstDayNextMonth = DateTime(date.year, date.month + 1, 1);
    return firstDayNextMonth.subtract(const Duration(days: 1)).day;
  }

  List<Map<String, String>> _getMatchesForDate(DateTime date) {
    int day = date.day;
    List<Map<String, String>> matches = [];

    // Rest day for day numbers divisible by 5
    if (day % 5 == 0) {
      return [];
    }

    if (day % 2 == 1) {
      matches.add({
        "time": "15:00",
        "game": "MPL ID Season 17",
        "match": "RRQ Hoshi vs ONIC Esports",
        "status": "LIVE",
      });
      matches.add({
        "time": "18:00",
        "game": "VCT Champions 2026",
        "match": "Paper Rex vs Sentinels",
        "status": "UPCOMING",
      });
    }
    if (day % 2 == 0) {
      matches.add({
        "time": "13:00",
        "game": "M8 World Championship",
        "match": "AP.Bren vs Selangor Red Giants",
        "status": "UPCOMING",
      });
      matches.add({
        "time": "19:30",
        "game": "PMGC 2026",
        "match": "Grand Finals - Match 1",
        "status": "UPCOMING",
      });
    }
    if (day % 3 == 0) {
      matches.add({
        "time": "21:00",
        "game": "VCT Champions 2026",
        "match": "Fnatic vs Gen.G Esports",
        "status": "UPCOMING",
      });
    }

    // Sort by time
    matches.sort((a, b) => a['time']!.compareTo(b['time']!));
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    int totalDays = _daysInMonth(_selectedDate);
    int currentDay = _selectedDate.day;
    List<Map<String, String>> activeMatches = _getMatchesForDate(_selectedDate);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        final months = AppTranslations.getMonths(currentLang);
        final daysOfWeek = AppTranslations.getDaysOfWeek(currentLang);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            title: Text(
              AppTranslations.translate(currentLang, 'tournament_calendar'),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            iconTheme: IconThemeData(color: textColor),
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BULAN DAN NAVIGASI
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${months[_selectedDate.month - 1]} ${_selectedDate.year}",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.chevron_left, color: textColor),
                          onPressed: () {
                            setState(() {
                              _selectedDate = DateTime(
                                _selectedDate.year,
                                _selectedDate.month - 1,
                                1,
                              );
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_right, color: textColor),
                          onPressed: () {
                            setState(() {
                              _selectedDate = DateTime(
                                _selectedDate.year,
                                _selectedDate.month + 1,
                                1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // HEADERS HARI (Sen, Sel, Rab, dst)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: daysOfWeek.map((day) {
                    return SizedBox(
                      width: 40,
                      child: Text(
                        day.length > 3 ? day.substring(0, 3) : day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: subTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),

                // GRID KALENDER BULANAN
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                    itemCount:
                        totalDays +
                        DateTime(
                          _selectedDate.year,
                          _selectedDate.month,
                          1,
                        ).weekday -
                        1,
                    itemBuilder: (context, index) {
                      int firstDayWeekday = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        1,
                      ).weekday; // 1 (Mon) - 7 (Sun)
                      int offset =
                          firstDayWeekday - 1; // offset sebelum tanggal 1

                      if (index < offset) {
                        return const SizedBox.shrink();
                      }

                      int dayNum = index - offset + 1;
                      bool isSelected = dayNum == currentDay;

                      // Cek apakah hari ini
                      DateTime now = DateTime.now();
                      bool isToday =
                          dayNum == now.day &&
                          _selectedDate.month == now.month &&
                          _selectedDate.year == now.year;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDate = DateTime(
                              _selectedDate.year,
                              _selectedDate.month,
                              dayNum,
                            );
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.deepOrangeAccent
                                : isToday
                                ? Colors.deepOrangeAccent.withValues(
                                    alpha: 0.15,
                                  )
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: Colors.deepOrangeAccent,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              "$dayNum",
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.black
                                    : isToday
                                    ? Colors.deepOrangeAccent
                                    : textColor,
                                fontSize: 15,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),

                Text(
                  AppTranslations.translate(currentLang, 'match_schedule_title')
                      .replaceAll('{day}', '$currentDay')
                      .replaceAll('{month}', months[_selectedDate.month - 1]),
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 15),

                // LIST PERTANDINGAN
                Expanded(
                  child: activeMatches.isEmpty
                      ? Center(
                          child: Text(
                            AppTranslations.translate(
                              currentLang,
                              'no_matches_today',
                            ),
                            style: TextStyle(color: subTextColor),
                          ),
                        )
                      : ListView.builder(
                          itemCount: activeMatches.length,
                          itemBuilder: (context, index) {
                            var match = activeMatches[index];
                            bool isLive = match['status'] == 'LIVE';

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LiveStreamingPage(
                                      title: match['game']!,
                                      subtitle: match['match']!,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: isDark
                                      ? []
                                      : [
                                          BoxShadow(
                                            color: Colors.grey.withValues(
                                              alpha: 0.08,
                                            ),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                  border: isLive
                                      ? Border.all(
                                          color: Colors.redAccent.withValues(
                                            alpha: 0.5,
                                          ),
                                          width: 1.5,
                                        )
                                      : Border.all(
                                          color: borderColor,
                                          width: 1,
                                        ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isLive
                                            ? Colors.red.withValues(alpha: 0.1)
                                            : Colors.orange.withValues(
                                                alpha: 0.1,
                                              ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            match['time']!,
                                            style: TextStyle(
                                              color: isLive
                                                  ? Colors.redAccent
                                                  : Colors.deepOrangeAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (isLive) ...[
                                            const SizedBox(height: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                "LIVE",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 8,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            match['game']!,
                                            style: TextStyle(
                                              color: subTextColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            match['match']!,
                                            style: TextStyle(
                                              color: textColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: subTextColor,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
