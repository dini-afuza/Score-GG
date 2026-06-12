import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../main.dart';
import '../models/tournament_model.dart';
import '../translation_helper.dart';

class TournamentPage extends StatefulWidget {
  final bool isTab;
  const TournamentPage({super.key, this.isTab = false});

  @override
  State<TournamentPage> createState() => _TournamentPageState();
}

class _TournamentPageState extends State<TournamentPage> {
  late Future<List<Tournament>> _tournamentList;
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Mobile Legends',
    'Valorant',
    'PUBG Mobile',
    'League of Legends',
    'Dota 2',
  ];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _tournamentList = DatabaseHelper.instance.readAllTournaments();
    });
  }

  Future<void> _toggleTournamentFavorite(
    Tournament tournament,
    String currentLang,
  ) async {
    final newStatus = tournament.isFavorite == 1 ? 0 : 1;
    await DatabaseHelper.instance.toggleTournamentFavorite(
      tournament.id!,
      newStatus,
    );
    _refreshData();

    final snackMsg = newStatus == 1
        ? currentLang == 'id'
              ? '${tournament.name} ditambahkan ke favorit'
              : currentLang == 'ja'
              ? '${tournament.name}がお気に入りに追加されました'
              : '${tournament.name} added to favorites'
        : AppTranslations.translate(
            currentLang,
            'tournament_removed_from_favorites',
          ).replaceAll('{name}', tournament.name);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackMsg),
          backgroundColor: newStatus == 1 ? Colors.green : Colors.redAccent,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _getTournamentStatus(String dateStr) {
    final date = DateTime.tryParse(dateStr);
    if (date == null) return "UPCOMING";
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final compareDate = DateTime(date.year, date.month, date.day);
    if (compareDate.isBefore(today)) {
      return "COMPLETED";
    } else if (compareDate.isAtSameMomentAs(today)) {
      return "LIVE";
    } else {
      return "UPCOMING";
    }
  }

  IconData _getGameIcon(String game) {
    switch (game.toLowerCase()) {
      case 'mobile legends':
        return Icons.bolt;
      case 'valorant':
        return Icons.shield;
      case 'pubg mobile':
        return Icons.sports_esports;
      case 'league of legends':
        return Icons.videogame_asset;
      case 'dota 2':
        return Icons.gamepad_outlined;
      default:
        return Icons.gamepad;
    }
  }

  Color _getGameColor(String game) {
    switch (game.toLowerCase()) {
      case 'mobile legends':
        return Colors.orangeAccent;
      case 'valorant':
        return Colors.redAccent;
      case 'pubg mobile':
        return Colors.greenAccent;
      case 'league of legends':
        return Colors.indigoAccent;
      case 'dota 2':
        return Colors.brown;
      default:
        return Colors.deepPurpleAccent;
    }
  }

  Gradient _getGameGradient(String game) {
    switch (game.toLowerCase()) {
      case 'mobile legends':
        return const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'valorant':
        return const LinearGradient(
          colors: [Color(0xFFE57373), Color(0xFFF44336)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'pubg mobile':
        return const LinearGradient(
          colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'league of legends':
        return const LinearGradient(
          colors: [
            Color.fromARGB(255, 83, 109, 254),
            Color.fromARGB(255, 83, 109, 254),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'dota 2':
        return const LinearGradient(
          colors: [
            Color.fromARGB(255, 121, 60, 25),
            Color.fromARGB(255, 150, 72, 36),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF9575CD), Color(0xFF673AB7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  String _formatDate(String dateStr, String currentLang) {
    final date = DateTime.tryParse(dateStr);
    if (date == null) return dateStr;
    if (currentLang == 'ja') {
      return DateFormat('yyyy年MM月dd日', 'ja').format(date);
    } else if (currentLang == 'id') {
      return DateFormat('dd MMM yyyy', 'id').format(date);
    } else {
      return DateFormat('dd MMM yyyy', 'en').format(date);
    }
  }

  void _showDeleteConfirmation(Tournament item) {
    final currentLang = languageNotifier.value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: dialogBgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppTranslations.translate(currentLang, 'delete_tournament_title'),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: Text(
            AppTranslations.translate(
              currentLang,
              'delete_tournament_confirm',
            ).replaceAll('{name}', item.name),
            style: TextStyle(color: subTextColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppTranslations.translate(currentLang, 'cancel'),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                await DatabaseHelper.instance.deleteTournament(item.id!);
                if (!context.mounted) return;
                Navigator.pop(context);
                _refreshData();
              },
              child: Text(
                AppTranslations.translate(currentLang, 'delete'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm({Tournament? tournament}) {
    final currentLang = languageNotifier.value;
    final nameCtrl = TextEditingController(text: tournament?.name ?? '');
    String selectedGame =
        tournament?.game ?? _categories[1]; // default ke Mobile Legends
    final dateCtrl = TextEditingController(
      text: tournament?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBgColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final inputFillColor = isDark
        ? const Color(0xFF1F2937)
        : const Color(0xFFF0F2F5);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade300;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tournament == null
                              ? AppTranslations.translate(
                                  currentLang,
                                  'add_tournament',
                                )
                              : AppTranslations.translate(
                                  currentLang,
                                  'edit_tournament_title',
                                ),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: subTextColor),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Name field
                    Text(
                      AppTranslations.translate(currentLang, 'tournament_name'),
                      style: TextStyle(color: subTextColor, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: AppTranslations.translate(
                          currentLang,
                          'tournament_name_hint',
                        ),
                        hintStyle: TextStyle(
                          color: subTextColor.withValues(alpha: 0.6),
                        ),
                        filled: true,
                        fillColor: inputFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor, width: 1),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Game field (Dropdown)
                    Text(
                      AppTranslations.translate(currentLang, 'game'),
                      style: TextStyle(color: subTextColor, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(canvasColor: sheetBgColor),
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedGame,
                        dropdownColor: sheetBgColor,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: inputFillColor,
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
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        items: _categories
                            .where((cat) => cat != 'All')
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedGame = val;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Date field (DatePicker trigger)
                    Text(
                      AppTranslations.translate(currentLang, 'execution_date'),
                      style: TextStyle(color: subTextColor, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: dateCtrl,
                      readOnly: true,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        suffixIcon: const Icon(
                          Icons.calendar_today,
                          color: Colors.deepOrangeAccent,
                        ),
                        filled: true,
                        fillColor: inputFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor, width: 1),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onTap: () async {
                        final initialDate =
                            DateTime.tryParse(dateCtrl.text) ?? DateTime.now();
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.dark(
                                  primary: Colors.deepOrangeAccent,
                                  onPrimary: Colors.white,
                                  surface: isDark
                                      ? const Color(0xFF111827)
                                      : Colors.white,
                                  onSurface: textColor,
                                  brightness: isDark
                                      ? Brightness.dark
                                      : Brightness.light,
                                ),
                                dialogTheme: DialogThemeData(
                                  backgroundColor: sheetBgColor,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (pickedDate != null) {
                          setModalState(() {
                            dateCtrl.text = DateFormat(
                              'yyyy-MM-dd',
                            ).format(pickedDate);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6B00), Color(0xFFFF8E3C)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            if (nameCtrl.text.trim().isEmpty) {
                              return;
                            }
                            final t = Tournament(
                              id: tournament?.id,
                              name: nameCtrl.text.trim(),
                              game: selectedGame,
                              date: dateCtrl.text,
                            );
                            if (tournament == null) {
                              await DatabaseHelper.instance.insertTournament(t);
                            } else {
                              await DatabaseHelper.instance.updateTournament(t);
                            }
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            _refreshData();
                          },
                          child: Text(
                            tournament == null
                                ? AppTranslations.translate(
                                    currentLang,
                                    'create_tournament',
                                  )
                                : AppTranslations.translate(
                                    currentLang,
                                    'save_changes',
                                  ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Gradient gradient,
    required IconData icon,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: subTextColor, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(color: subTextColor, fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(List<Tournament> list, String currentLang) {
    final total = list.length;
    final live = list
        .where((t) => _getTournamentStatus(t.date) == 'LIVE')
        .length;
    final upcoming = list
        .where((t) => _getTournamentStatus(t.date) == 'UPCOMING')
        .length;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalBg = isDark
        ? const LinearGradient(colors: [Color(0xFF1F2937), Color(0xFF111827)])
        : const LinearGradient(colors: [Colors.white, Colors.white]);
    final totalTextColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final totalSubTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final totalBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade200;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: AppTranslations.translate(currentLang, 'total_tournaments'),
            value: "$total",
            gradient: totalBg,
            icon: Icons.emoji_events,
            textColor: totalTextColor,
            subTextColor: totalSubTextColor,
            borderColor: totalBorderColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: AppTranslations.translate(currentLang, 'live_now'),
            value: "$live",
            gradient: const LinearGradient(
              colors: [Color(0xFF7F1D1D), Color(0xFF991B1B)],
            ),
            icon: Icons.live_tv,
            textColor: Colors.white,
            subTextColor: Colors.white70,
            borderColor: Colors.transparent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            title: AppTranslations.translate(currentLang, 'status_upcoming'),
            value: "$upcoming",
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
            ),
            icon: Icons.upcoming,
            textColor: Colors.white,
            subTextColor: Colors.white70,
            borderColor: Colors.transparent,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters(String currentLang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBgColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final textColor = isDark ? Colors.grey[400]! : const Color(0xFF6C727F);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade300;

    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFFFF6B00), Color(0xFFFF8E3C)],
                      )
                    : null,
                color: isSelected ? null : chipBgColor,
                borderRadius: BorderRadius.circular(20),
                border: isSelected ? null : Border.all(color: borderColor),
                boxShadow: isSelected || isDark
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.06),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
              ),
              alignment: Alignment.center,
              child: Text(
                category == 'All'
                    ? AppTranslations.translate(currentLang, 'all')
                    : category,
                style: TextStyle(
                  color: isSelected ? Colors.white : textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTournamentCard(Tournament item, String currentLang) {
    final status = _getTournamentStatus(item.date);
    final gameColor = _getGameColor(item.game);
    final gameIcon = _getGameIcon(item.game);
    final gameGradient = _getGameGradient(item.game);

    Color statusColor;
    switch (status) {
      case 'LIVE':
        statusColor = Colors.redAccent;
        break;
      case 'COMPLETED':
        statusColor = Colors.grey;
        break;
      default:
        statusColor = Colors.blueAccent;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: status == 'LIVE'
              ? Colors.redAccent.withValues(alpha: 0.3)
              : borderColor,
          width: status == 'LIVE' ? 1.5 : 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.08),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: Row(
        children: [
          // Game badge icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: gameGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(gameIcon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: gameColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.game,
                        style: TextStyle(
                          color: gameColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        AppTranslations.translate(
                          currentLang,
                          'status_${status.toLowerCase()}',
                        ),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: subTextColor, size: 12),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(item.date, currentLang),
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  item.isFavorite == 1 ? Icons.star : Icons.star_border,
                  color: item.isFavorite == 1 ? Colors.amber : subTextColor,
                  size: 20,
                ),
                onPressed: () => _toggleTournamentFavorite(item, currentLang),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit,
                  color: Colors.amberAccent,
                  size: 20,
                ),
                onPressed: () => _showForm(tournament: item),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => _showDeleteConfirmation(item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: widget.isTab
              ? null
              : AppBar(
                  title: Text(
                    AppTranslations.translate(
                      currentLang,
                      'esports_tournament',
                    ),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: cardColor,
                  iconTheme: IconThemeData(color: textColor),
                  elevation: 0,
                ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header title if nested inside tabs (as tab has no appBar)
                  if (widget.isTab) ...[
                    const SizedBox(height: 16),
                    Text(
                      AppTranslations.translate(
                        currentLang,
                        'tournament_league',
                      ),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    const SizedBox(height: 10),
                  ],

                  // CRUD Data Stream
                  Expanded(
                    child: FutureBuilder<List<Tournament>>(
                      future: _tournamentList,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.deepOrangeAccent,
                            ),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: Text(
                                  AppTranslations.translate(
                                    currentLang,
                                    'no_tournaments_available',
                                  ),
                                  style: TextStyle(
                                    color: subTextColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrangeAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () => _showForm(),
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  AppTranslations.translate(
                                    currentLang,
                                    'add_tournament',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        final allTournaments = snapshot.data!;
                        final filteredTournaments = allTournaments.where((t) {
                          if (_selectedCategory == 'All') return true;
                          return t.game.toLowerCase() ==
                              _selectedCategory.toLowerCase();
                        }).toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatsSection(allTournaments, currentLang),
                            const SizedBox(height: 20),
                            _buildCategoryFilters(currentLang),
                            const SizedBox(height: 16),
                            Expanded(
                              child: filteredTournaments.isEmpty
                                  ? Center(
                                      child: Text(
                                        AppTranslations.translate(
                                          currentLang,
                                          'no_tournaments_category',
                                        ),
                                        style: TextStyle(
                                          color: subTextColor,
                                          fontSize: 15,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: filteredTournaments.length,
                                      itemBuilder: (context, i) {
                                        return _buildTournamentCard(
                                          filteredTournaments[i],
                                          currentLang,
                                        );
                                      },
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.deepOrangeAccent,
            onPressed: () => _showForm(),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        );
      },
    );
  }
}
