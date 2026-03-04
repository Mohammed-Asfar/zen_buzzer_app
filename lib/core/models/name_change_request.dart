/// Status of a name change request.
enum NameChangeStatus { pending, approved, denied }

/// A request from a player to change their team name.
class NameChangeRequest {
  final String playerId;
  final String oldName;
  final String newName;
  NameChangeStatus status;
  final DateTime requestedAt;

  NameChangeRequest({
    required this.playerId,
    required this.oldName,
    required this.newName,
    this.status = NameChangeStatus.pending,
    DateTime? requestedAt,
  }) : requestedAt = requestedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'playerId': playerId,
    'oldName': oldName,
    'newName': newName,
    'status': status.name,
    'requestedAt': requestedAt.toIso8601String(),
  };
}
