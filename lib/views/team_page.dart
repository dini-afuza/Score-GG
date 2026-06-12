import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import '../database/database_helper.dart';
import '../main.dart';
import '../models/team_model.dart';
import '../models/player_model.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  late Future<List<EsportsTeam>> _teamList;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _teamList = DatabaseHelper.instance.readAllTeams();
    });
  }

  void _showTeamForm(String currentLang, {EsportsTeam? team}) {
    final nameCtrl = TextEditingController(text: team?.teamName ?? '');
    final divCtrl = TextEditingController(text: team?.division ?? '');
    final memCtrl = TextEditingController(
      text: team?.members.toString() ?? '5',
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBgColor = isDark ? const Color(0xFF1E1E26) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final labelColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: AppTranslations.translate(currentLang, 'team_name'),
                labelStyle: TextStyle(color: labelColor),
              ),
            ),
            TextField(
              controller: divCtrl,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: AppTranslations.translate(currentLang, 'division'),
                labelStyle: TextStyle(color: labelColor),
              ),
            ),
            TextField(
              controller: memCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: AppTranslations.translate(currentLang, 'total_members'),
                labelStyle: TextStyle(color: labelColor),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final t = EsportsTeam(
                    id: team?.id,
                    teamName: nameCtrl.text.trim(),
                    division: divCtrl.text.trim(),
                    members: int.tryParse(memCtrl.text.trim()) ?? 5,
                    isFavorite: team?.isFavorite ?? 0,
                  );
                  if (team == null) {
                    await DatabaseHelper.instance.insertTeam(t);
                  } else {
                    await DatabaseHelper.instance.updateTeam(t);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _refreshData();
                },
                child: Text(
                  team == null
                      ? AppTranslations.translate(currentLang, 'create')
                      : AppTranslations.translate(currentLang, 'update'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF1E1E26) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: Text(
              AppTranslations.translate(currentLang, 'esports_teams_title'),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            backgroundColor: cardColor,
            iconTheme: IconThemeData(color: textColor),
            elevation: 0,
          ),
          body: FutureBuilder<List<EsportsTeam>>(
            future: _teamList,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    AppTranslations.translate(currentLang, 'no_data_available'),
                    style: TextStyle(color: subTextColor, fontSize: 16),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, i) {
                  final team = snapshot.data![i];
                  return TeamCardItem(
                    key: ValueKey(team.id),
                    team: team,
                    currentLang: currentLang,
                    onRefresh: _refreshData,
                    onEdit: () => _showTeamForm(currentLang, team: team),
                  );
                },
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.deepOrangeAccent,
            onPressed: () => _showTeamForm(currentLang),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}

// ── CUSTOM STATEFUL CARD WIDGET FOR DYNAMIC TEAM EXPANSION & PLAYER CRUD ──────
class TeamCardItem extends StatefulWidget {
  final EsportsTeam team;
  final String currentLang;
  final VoidCallback onRefresh;
  final VoidCallback onEdit;

  const TeamCardItem({
    super.key,
    required this.team,
    required this.currentLang,
    required this.onRefresh,
    required this.onEdit,
  });

  @override
  State<TeamCardItem> createState() => _TeamCardItemState();
}

class _TeamCardItemState extends State<TeamCardItem> {
  bool _isExpanded = false;
  List<Player> _players = [];
  bool _isLoadingPlayers = false;

  @override
  void initState() {
    super.initState();
    if (_isExpanded) {
      _loadPlayers();
    }
  }

  Future<void> _loadPlayers() async {
    setState(() => _isLoadingPlayers = true);
    final players = await DatabaseHelper.instance.readPlayersByTeam(widget.team.id!);
    if (mounted) {
      setState(() {
        _players = players;
        _isLoadingPlayers = false;
      });
    }
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    if (_isExpanded) {
      _loadPlayers();
    }
  }

  Future<void> _toggleTeamFavorite() async {
    final newStatus = widget.team.isFavorite == 1 ? 0 : 1;
    await DatabaseHelper.instance.toggleTeamFavorite(widget.team.id!, newStatus);
    widget.onRefresh();

    final snackMsg = newStatus == 1
        ? widget.currentLang == 'id'
            ? '${widget.team.teamName} ditambahkan ke favorit'
            : widget.currentLang == 'ja'
                ? '${widget.team.teamName}がお気に入りに追加されました'
                : '${widget.team.teamName} added to favorites'
        : AppTranslations.translate(widget.currentLang, 'team_removed_from_favorites')
            .replaceAll('{name}', widget.team.teamName);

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

  Future<void> _togglePlayerFavorite(Player player) async {
    final newStatus = player.isFavorite == 1 ? 0 : 1;
    await DatabaseHelper.instance.togglePlayerFavorite(player.id!, newStatus);
    _loadPlayers();

    final snackMsg = newStatus == 1
        ? widget.currentLang == 'id'
            ? '${player.playerName} ditambahkan ke favorit'
            : widget.currentLang == 'ja'
                ? '${player.playerName}がお気に入りに追加されました'
                : '${player.playerName} added to favorites'
        : AppTranslations.translate(widget.currentLang, 'player_removed_from_favorites')
            .replaceAll('{name}', player.playerName);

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

  void _showPlayerForm({Player? player}) {
    final nameCtrl = TextEditingController(text: player?.playerName ?? '');
    final roleCtrl = TextEditingController(text: player?.role ?? '');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBgColor = isDark ? const Color(0xFF1E1E26) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final labelColor = isDark ? Colors.grey : const Color(0xFF6C727F);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: AppTranslations.translate(widget.currentLang, 'player_name'),
                labelStyle: TextStyle(color: labelColor),
              ),
            ),
            TextField(
              controller: roleCtrl,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: AppTranslations.translate(widget.currentLang, 'role'),
                labelStyle: TextStyle(color: labelColor),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final p = Player(
                    id: player?.id,
                    teamId: widget.team.id!,
                    playerName: nameCtrl.text.trim(),
                    role: roleCtrl.text.trim(),
                    isFavorite: player?.isFavorite ?? 0,
                  );
                  if (player == null) {
                    await DatabaseHelper.instance.insertPlayer(p);
                  } else {
                    await DatabaseHelper.instance.updatePlayer(p);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadPlayers();
                },
                child: Text(
                  player == null
                      ? AppTranslations.translate(widget.currentLang, 'create')
                      : AppTranslations.translate(widget.currentLang, 'update'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E26) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.08),
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        children: [
          // Header Card (Tapping toggles expansion)
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Game controller icon / Badge division
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.sports_esports,
                      color: Colors.deepOrangeAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Team info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.team.teamName,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${AppTranslations.translate(widget.currentLang, 'division')}: ${widget.team.division}",
                          style: TextStyle(
                            color: subTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Actions (Star, Edit, Delete)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          widget.team.isFavorite == 1 ? Icons.star : Icons.star_border,
                          color: widget.team.isFavorite == 1 ? Colors.amber : subTextColor,
                        ),
                        onPressed: _toggleTeamFavorite,
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.amber, size: 20),
                        onPressed: widget.onEdit,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        onPressed: () async {
                          await DatabaseHelper.instance.deleteTeam(widget.team.id!);
                          widget.onRefresh();
                        },
                      ),
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: subTextColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Expanded Area: Players Roster
          if (_isExpanded) ...[
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppTranslations.translate(widget.currentLang, 'players').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 16, color: Colors.deepOrangeAccent),
                        label: Text(
                          AppTranslations.translate(widget.currentLang, 'add_player'),
                          style: const TextStyle(color: Colors.deepOrangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () => _showPlayerForm(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  if (_isLoadingPlayers)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else if (_players.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          AppTranslations.translate(widget.currentLang, 'no_data_available'),
                          style: TextStyle(color: subTextColor, fontSize: 13),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _players.length,
                      itemBuilder: (context, idx) {
                        final player = _players[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.01),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.person_outline, size: 16, color: Colors.deepOrangeAccent),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      player.playerName,
                                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    Text(
                                      player.role,
                                      style: TextStyle(color: subTextColor, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              // Player favoriting, edit, delete
                              IconButton(
                                icon: Icon(
                                  player.isFavorite == 1 ? Icons.star : Icons.star_border,
                                  color: player.isFavorite == 1 ? Colors.amber : subTextColor,
                                  size: 20,
                                ),
                                onPressed: () => _togglePlayerFavorite(player),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.amber, size: 18),
                                onPressed: () => _showPlayerForm(player: player),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                onPressed: () async {
                                  await DatabaseHelper.instance.deletePlayer(player.id!);
                                  _loadPlayers();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
