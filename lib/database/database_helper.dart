import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/player_model.dart';
import '../models/team_model.dart';
import '../models/tournament_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('score_gg.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Tabel Turnamen (Fitur A)
    await db.execute('''
      CREATE TABLE tournaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        game TEXT NOT NULL,
        date TEXT NOT NULL,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    // Tabel Tim (Fitur B)
    await db.execute('''
      CREATE TABLE teams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        teamName TEXT NOT NULL,
        division TEXT NOT NULL,
        members INTEGER NOT NULL,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    // Tabel Player
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        teamId INTEGER NOT NULL,
        playerName TEXT NOT NULL,
        role TEXT NOT NULL,
        isFavorite INTEGER DEFAULT 0,
        FOREIGN KEY (teamId) REFERENCES teams (id) ON DELETE CASCADE
      )
    ''');

    // Suntik Data Dummy Minimal 5 Data per Fitur sesuai spesifikasi tugas
    await db.insert('tournaments', {
      'name': 'MPL Indonesia S17',
      'game': 'Mobile Legends',
      'date': '2026-08-12',
      'isFavorite': 1,
    });
    await db.insert('tournaments', {
      'name': 'PMPL SEA Championship',
      'game': 'PUBG Mobile',
      'date': '2026-09-05',
      'isFavorite': 0,
    });
    await db.insert('tournaments', {
      'name': 'VCT Pacific Stage 2',
      'game': 'Valorant',
      'date': '2026-07-20',
      'isFavorite': 1,
    });
    await db.insert('tournaments', {
      'name': 'LCK 2026 Season',
      'game': 'League of Legends',
      'date': '2026-09-13',
      'isFavorite': 0,
    });
    await db.insert('tournaments', {
      'name': 'The International 2026',
      'game': 'Dota 2',
      'date': '2026-08-13 - 2026-08-23',
      'isFavorite': 0,
    });

    await db.insert('teams', {
      'teamName': 'RRQ Hoshi',
      'division': 'Mobile Legends',
      'members': 5,
      'isFavorite': 1,
    });
    await db.insert('teams', {
      'teamName': 'Bigetron Red Aliens',
      'division': 'PUBG Mobile',
      'members': 3,
      'isFavorite': 0,
    });
    await db.insert('teams', {
      'teamName': 'PRX Esports',
      'division': 'Valorant',
      'members': 4,
      'isFavorite': 1,
    });
    await db.insert('teams', {
      'teamName': 'T1 Esports',
      'division': 'League of Legends',
      'members': 3,
      'isFavorite': 0,
    });
    await db.insert('teams', {
      'teamName': 'Team Liquid',
      'division': 'Dota 2',
      'members': 3,
      'isFavorite': 0,
    });

    // Dummy Players
    // RRQ Hoshi (teamId = 1)
    await db.insert('players', {'teamId': 1, 'playerName': 'Sutsujin', 'role': 'Jungler', 'isFavorite': 1});
    await db.insert('players', {'teamId': 1, 'playerName': 'Skylar', 'role': 'Gold Laner', 'isFavorite': 1});
    await db.insert('players', {'teamId': 1, 'playerName': 'Dyrennn', 'role': 'EXP Laner', 'isFavorite': 0});
    await db.insert('players', {'teamId': 1, 'playerName': 'Idok', 'role': 'Roamer', 'isFavorite': 0});
    await db.insert('players', {'teamId': 1, 'playerName': 'Clayyy', 'role': 'Mid Laner', 'isFavorite': 0});

    // Bigetron Red Aliens (teamId = 2)
    await db.insert('players', {'teamId': 2, 'playerName': 'Zuxxy', 'role': 'Sniper', 'isFavorite': 0});
    await db.insert('players', {'teamId': 2, 'playerName': 'Luxxy', 'role': 'Rusher', 'isFavorite': 0});
    await db.insert('players', {'teamId': 2, 'playerName': 'Ryzen', 'role': 'Rusher', 'isFavorite': 0});

    // PRX Esports (teamId = 3)
    await db.insert('players', {'teamId': 3, 'playerName': 'f0rsakeN', 'role': 'Flex', 'isFavorite': 1});
    await db.insert('players', {'teamId': 3, 'playerName': 'd4v41', 'role': 'Initiator', 'isFavorite': 1});
    await db.insert('players', {'teamId': 3, 'playerName': 'something', 'role': 'Duelist', 'isFavorite': 0});
    await db.insert('players', {'teamId': 3, 'playerName': 'mindfreak', 'role': 'Controller', 'isFavorite': 0});

    // T1 Esports (teamId = 4)
    await db.insert('players', {'teamId': 4, 'playerName': 'Faker', 'role': 'Mid Laner', 'isFavorite': 1});
    await db.insert('players', {'teamId': 4, 'playerName': 'Gumayusi', 'role': 'AD Carry', 'isFavorite': 0});
    await db.insert('players', {'teamId': 4, 'playerName': 'Keria', 'role': 'Support', 'isFavorite': 0});

    // Team Liquid (teamId = 5)
    await db.insert('players', {'teamId': 5, 'playerName': 'Nisha', 'role': 'Solo Mid', 'isFavorite': 0});
    await db.insert('players', {'teamId': 5, 'playerName': 'miCKe', 'role': 'Carry', 'isFavorite': 0});
    await db.insert('players', {'teamId': 5, 'playerName': 'Insania', 'role': 'Support/Captain', 'isFavorite': 0});
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS players');
      await db.execute('DROP TABLE IF EXISTS teams');
      await db.execute('DROP TABLE IF EXISTS tournaments');
      await _createDB(db, newVersion);
    }
  }

  // ================= CRUD TOURNAMENTS =================
  Future<int> insertTournament(Tournament tournament) async {
    final db = await instance.database;
    return await db.insert('tournaments', tournament.toMap());
  }

  Future<List<Tournament>> readAllTournaments() async {
    final db = await instance.database;
    final result = await db.query('tournaments', orderBy: 'id DESC');
    return result.map((json) => Tournament.fromMap(json)).toList();
  }

  Future<int> updateTournament(Tournament tournament) async {
    final db = await instance.database;
    return await db.update(
      'tournaments',
      tournament.toMap(),
      where: 'id = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await instance.database;
    return await db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  // ================= CRUD TEAMS =================
  Future<int> insertTeam(EsportsTeam team) async {
    final db = await instance.database;
    return await db.insert('teams', team.toMap());
  }

  Future<List<EsportsTeam>> readAllTeams() async {
    final db = await instance.database;
    final result = await db.query('teams', orderBy: 'id DESC');
    return result.map((json) => EsportsTeam.fromMap(json)).toList();
  }

  Future<int> updateTeam(EsportsTeam team) async {
    final db = await instance.database;
    return await db.update(
      'teams',
      team.toMap(),
      where: 'id = ?',
      whereArgs: [team.id],
    );
  }

  Future<int> deleteTeam(int id) async {
    final db = await instance.database;
    return await db.delete('teams', where: 'id = ?', whereArgs: [id]);
  }

  // ================= CRUD PLAYERS =================
  Future<int> insertPlayer(Player player) async {
    final db = await instance.database;
    return await db.insert('players', player.toMap());
  }

  Future<List<Player>> readPlayersByTeam(int teamId) async {
    final db = await instance.database;
    final result = await db.query('players', where: 'teamId = ?', whereArgs: [teamId], orderBy: 'id ASC');
    return result.map((json) => Player.fromMap(json)).toList();
  }

  Future<int> updatePlayer(Player player) async {
    final db = await instance.database;
    return await db.update(
      'players',
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    final db = await instance.database;
    return await db.delete('players', where: 'id = ?', whereArgs: [id]);
  }

  // ================= FAVORITES HELPER =================
  Future<int> toggleTeamFavorite(int teamId, int isFavorite) async {
    final db = await instance.database;
    return await db.update(
      'teams',
      {'isFavorite': isFavorite},
      where: 'id = ?',
      whereArgs: [teamId],
    );
  }

  Future<int> togglePlayerFavorite(int playerId, int isFavorite) async {
    final db = await instance.database;
    return await db.update(
      'players',
      {'isFavorite': isFavorite},
      where: 'id = ?',
      whereArgs: [playerId],
    );
  }

  Future<int> toggleTournamentFavorite(int tournamentId, int isFavorite) async {
    final db = await instance.database;
    return await db.update(
      'tournaments',
      {'isFavorite': isFavorite},
      where: 'id = ?',
      whereArgs: [tournamentId],
    );
  }

  Future<List<EsportsTeam>> readFavoriteTeams() async {
    final db = await instance.database;
    final result = await db.query('teams', where: 'isFavorite = 1', orderBy: 'id DESC');
    return result.map((json) => EsportsTeam.fromMap(json)).toList();
  }

  Future<List<Map<String, dynamic>>> readFavoritePlayers() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT p.*, t.teamName, t.division
      FROM players p
      INNER JOIN teams t ON p.teamId = t.id
      WHERE p.isFavorite = 1
      ORDER BY p.id DESC
    ''');
    return result;
  }

  Future<List<Tournament>> readFavoriteTournaments() async {
    final db = await instance.database;
    final result = await db.query('tournaments', where: 'isFavorite = 1', orderBy: 'id DESC');
    return result.map((json) => Tournament.fromMap(json)).toList();
  }
}
