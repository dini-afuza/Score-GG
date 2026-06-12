class Player {
  final int? id;
  final int teamId;
  final String playerName;
  final String role;
  final int isFavorite;

  Player({
    this.id,
    required this.teamId,
    required this.playerName,
    required this.role,
    this.isFavorite = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'playerName': playerName,
      'role': role,
      'isFavorite': isFavorite,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      teamId: map['teamId'],
      playerName: map['playerName'],
      role: map['role'],
      isFavorite: map['isFavorite'] ?? 0,
    );
  }
}
