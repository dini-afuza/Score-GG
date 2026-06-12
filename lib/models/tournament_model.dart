class Tournament {
  final int? id;
  final String name;
  final String game;
  final String date;
  final int isFavorite;

  Tournament({
    this.id,
    required this.name,
    required this.game,
    required this.date,
    this.isFavorite = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'game': game,
      'date': date,
      'isFavorite': isFavorite,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'],
      name: map['name'],
      game: map['game'],
      date: map['date'],
      isFavorite: map['isFavorite'] ?? 0,
    );
  }
}