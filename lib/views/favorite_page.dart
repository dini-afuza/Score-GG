import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../database/database_helper.dart';
import '../main.dart';
import '../models/team_model.dart';
import '../models/tournament_model.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  List<EsportsTeam> _favTeams = [];
  List<Map<String, dynamic>> _favPlayers = [];
  List<Tournament> _favTournaments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final teams = await DatabaseHelper.instance.readFavoriteTeams();
    final players = await DatabaseHelper.instance.readFavoritePlayers();
    final tournaments = await DatabaseHelper.instance.readFavoriteTournaments();
    if (mounted) {
      setState(() {
        _favTeams = teams;
        _favPlayers = players;
        _favTournaments = tournaments;
        _isLoading = false;
      });
    }
  }

  Future<void> _removeTeamFavorite(int teamId, String teamName, String currentLang) async {
    await DatabaseHelper.instance.toggleTeamFavorite(teamId, 0);
    _loadFavorites();

    final snackBarText = AppTranslations.translate(currentLang, 'team_removed_from_favorites')
        .replaceAll('{name}', teamName);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackBarText),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _removePlayerFavorite(int playerId, String playerName, String currentLang) async {
    await DatabaseHelper.instance.togglePlayerFavorite(playerId, 0);
    _loadFavorites();

    final snackBarText = AppTranslations.translate(currentLang, 'player_removed_from_favorites')
        .replaceAll('{name}', playerName);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackBarText),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _removeTournamentFavorite(int tournamentId, String tournamentName, String currentLang) async {
    await DatabaseHelper.instance.toggleTournamentFavorite(tournamentId, 0);
    _loadFavorites();

    final snackBarText = AppTranslations.translate(currentLang, 'tournament_removed_from_favorites')
        .replaceAll('{name}', tournamentName);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackBarText),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
        ),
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
          colors: [Color(0xFF536DFE), Color(0xFF3F51B5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'dota 2':
        return const LinearGradient(
          colors: [Color(0xFF793C19), Color(0xFF964824)],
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBgColor = isDark ? const Color(0xFF0B0E14) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF151922) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: scaffoldBgColor,
            appBar: AppBar(
              title: Text(
                AppTranslations.translate(currentLang, 'favourite'),
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              backgroundColor: cardColor,
              foregroundColor: textColor,
              elevation: 0,
              bottom: TabBar(
                labelColor: Colors.deepOrangeAccent,
                unselectedLabelColor: subTextColor,
                indicatorColor: Colors.deepOrangeAccent,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: AppTranslations.translate(currentLang, 'teams')),
                  Tab(text: AppTranslations.translate(currentLang, 'favorite_players')),
                  Tab(text: AppTranslations.translate(currentLang, 'tournament')),
                ],
              ),
            ),
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      // TAB 1: TEAMS
                      _buildTeamsTab(currentLang, cardColor, textColor, subTextColor),
                      // TAB 2: PLAYERS
                      _buildPlayersTab(currentLang, cardColor, textColor, subTextColor),
                      // TAB 3: TOURNAMENTS
                      _buildTournamentsTab(currentLang, cardColor, textColor, subTextColor),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildTeamsTab(String currentLang, Color cardColor, Color textColor, Color subTextColor) {
    if (_favTeams.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_border, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                AppTranslations.translate(currentLang, 'no_favorite_teams'),
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                AppTranslations.translate(currentLang, 'add_favorite_teams_sub'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subTextColor, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favTeams.length,
      itemBuilder: (context, index) {
        final team = _favTeams[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sports_esports, color: Colors.deepOrangeAccent, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.teamName,
                      style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      team.division,
                      style: const TextStyle(color: Colors.deepOrangeAccent, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.star, color: Colors.amber, size: 28),
                onPressed: () => _removeTeamFavorite(team.id!, team.teamName, currentLang),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlayersTab(String currentLang, Color cardColor, Color textColor, Color subTextColor) {
    if (_favPlayers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_outline, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                AppTranslations.translate(currentLang, 'no_favorite_players'),
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                AppTranslations.translate(currentLang, 'add_favorite_players_sub'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subTextColor, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favPlayers.length,
      itemBuilder: (context, index) {
        final player = _favPlayers[index];
        final id = player['id'] as int;
        final name = player['playerName'] as String;
        final role = player['role'] as String;
        final teamName = player['teamName'] as String;
        final division = player['division'] as String;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_outline, color: Colors.deepOrangeAccent, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$role ($teamName - $division)",
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.star, color: Colors.amber, size: 28),
                onPressed: () => _removePlayerFavorite(id, name, currentLang),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTournamentsTab(String currentLang, Color cardColor, Color textColor, Color subTextColor) {
    if (_favTournaments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                AppTranslations.translate(currentLang, 'no_tournaments_available'),
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                AppTranslations.translate(currentLang, 'no_tournaments_category'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subTextColor, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favTournaments.length,
      itemBuilder: (context, index) {
        final tournament = _favTournaments[index];
        final status = _getTournamentStatus(tournament.date);
        final gameGradient = _getGameGradient(tournament.game);
        final gameIcon = _getGameIcon(tournament.game);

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

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: status == 'LIVE'
                  ? Colors.redAccent.withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.03),
              width: status == 'LIVE' ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  gradient: gameGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(gameIcon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            AppTranslations.translate(currentLang, 'status_${status.toLowerCase()}'),
                            style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tournament.game,
                          style: const TextStyle(color: Colors.deepOrangeAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tournament.name,
                      style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 10, color: subTextColor),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(tournament.date, currentLang),
                          style: TextStyle(color: subTextColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.star, color: Colors.amber, size: 28),
                onPressed: () => _removeTournamentFavorite(tournament.id!, tournament.name, currentLang),
              ),
            ],
          ),
        );
      },
    );
  }
}
