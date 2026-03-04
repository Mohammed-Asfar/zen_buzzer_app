/// Represents a connected player/team in the buzzer system.
class Player {
  final String id;
  String teamName;
  final DateTime joinedAt;
  bool isOnline;
  bool hasBuzzed;
  int? buzzRank;
  DateTime? buzzTime;

  Player({
    required this.id,
    required this.teamName,
    required this.joinedAt,
    this.isOnline = true,
    this.hasBuzzed = false,
    this.buzzRank,
    this.buzzTime,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'teamName': teamName,
    'joinedAt': joinedAt.toIso8601String(),
    'isOnline': isOnline,
    'hasBuzzed': hasBuzzed,
    'buzzRank': buzzRank,
    'buzzTime': buzzTime?.toIso8601String(),
  };

  Player copyWith({
    String? id,
    String? teamName,
    DateTime? joinedAt,
    bool? isOnline,
    bool? hasBuzzed,
    int? buzzRank,
    DateTime? buzzTime,
  }) {
    return Player(
      id: id ?? this.id,
      teamName: teamName ?? this.teamName,
      joinedAt: joinedAt ?? this.joinedAt,
      isOnline: isOnline ?? this.isOnline,
      hasBuzzed: hasBuzzed ?? this.hasBuzzed,
      buzzRank: buzzRank ?? this.buzzRank,
      buzzTime: buzzTime ?? this.buzzTime,
    );
  }
}
