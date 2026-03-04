/// Represents the state of a buzzer round.
enum RoundState { idle, open, closed }

/// A single buzzer round with its results.
class Round {
  final int number;
  RoundState state;
  final List<BuzzRecord> buzzes;
  DateTime? openedAt;
  DateTime? closedAt;
  int? timerDuration; // seconds

  Round({
    required this.number,
    this.state = RoundState.idle,
    List<BuzzRecord>? buzzes,
    this.openedAt,
    this.closedAt,
    this.timerDuration,
  }) : buzzes = buzzes ?? [];

  Map<String, dynamic> toJson() => {
    'number': number,
    'state': state.name,
    'buzzes': buzzes.map((b) => b.toJson()).toList(),
    'openedAt': openedAt?.toIso8601String(),
    'closedAt': closedAt?.toIso8601String(),
    'timerDuration': timerDuration,
  };

  Round copyWith({
    int? number,
    RoundState? state,
    List<BuzzRecord>? buzzes,
    DateTime? openedAt,
    DateTime? closedAt,
    int? timerDuration,
  }) {
    return Round(
      number: number ?? this.number,
      state: state ?? this.state,
      buzzes: buzzes ?? List.from(this.buzzes),
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      timerDuration: timerDuration ?? this.timerDuration,
    );
  }
}

/// A record of a single buzz during a round.
class BuzzRecord {
  final String playerId;
  final String teamName;
  final int rank;
  final Duration responseTime;
  final DateTime timestamp;

  BuzzRecord({
    required this.playerId,
    required this.teamName,
    required this.rank,
    required this.responseTime,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'playerId': playerId,
    'teamName': teamName,
    'rank': rank,
    'responseTimeMs': responseTime.inMilliseconds,
    'timestamp': timestamp.toIso8601String(),
  };
}
