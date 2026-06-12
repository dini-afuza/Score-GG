class EsportsTeam {
  final int? id;
  final String teamName;
  final String division;
  final int members;
  final int isFavorite;

  EsportsTeam({
    this.id,
    required this.teamName,
    required this.division,
    required this.members,
    this.isFavorite = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamName': teamName,
      'division': division,
      'members': members,
      'isFavorite': isFavorite,
    };
  }

  factory EsportsTeam.fromMap(Map<String, dynamic> map) {
    return EsportsTeam(
      id: map['id'],
      teamName: map['teamName'],
      division: map['division'],
      members: map['members'],
      isFavorite: map['isFavorite'] ?? 0,
    );
  }
}