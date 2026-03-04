import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zen_buzzer_app/core/constants.dart';
import 'package:zen_buzzer_app/core/models/name_change_request.dart';
import 'package:zen_buzzer_app/core/models/player.dart';
import 'package:zen_buzzer_app/core/models/round.dart';

/// Immutable snapshot of the entire game state.
class GameStateModel {
  final List<Player> players;
  final Round currentRound;
  final List<Round> roundHistory;
  final List<NameChangeRequest> nameChangeRequests;
  final bool isJoinLocked;
  final bool soundEnabled;
  final int timerDuration;
  final int timerRemaining;
  final bool timerRunning;
  final bool serverRunning;
  final String? joinUrl;
  final String? errorMessage;

  const GameStateModel({
    this.players = const [],
    required this.currentRound,
    this.roundHistory = const [],
    this.nameChangeRequests = const [],
    this.isJoinLocked = false,
    this.soundEnabled = true,
    this.timerDuration = AppConstants.defaultTimerDuration,
    this.timerRemaining = AppConstants.defaultTimerDuration,
    this.timerRunning = false,
    this.serverRunning = false,
    this.joinUrl,
    this.errorMessage,
  });

  factory GameStateModel.initial() =>
      GameStateModel(currentRound: Round(number: 1));

  GameStateModel copyWith({
    List<Player>? players,
    Round? currentRound,
    List<Round>? roundHistory,
    List<NameChangeRequest>? nameChangeRequests,
    bool? isJoinLocked,
    bool? soundEnabled,
    int? timerDuration,
    int? timerRemaining,
    bool? timerRunning,
    bool? serverRunning,
    String? joinUrl,
    String? errorMessage,
  }) {
    return GameStateModel(
      players: players ?? this.players,
      currentRound: currentRound ?? this.currentRound,
      roundHistory: roundHistory ?? this.roundHistory,
      nameChangeRequests: nameChangeRequests ?? this.nameChangeRequests,
      isJoinLocked: isJoinLocked ?? this.isJoinLocked,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      timerDuration: timerDuration ?? this.timerDuration,
      timerRemaining: timerRemaining ?? this.timerRemaining,
      timerRunning: timerRunning ?? this.timerRunning,
      serverRunning: serverRunning ?? this.serverRunning,
      joinUrl: joinUrl ?? this.joinUrl,
      errorMessage: errorMessage,
    );
  }

  int get onlinePlayerCount => players.where((p) => p.isOnline).length;
  int get buzzedPlayerCount => currentRound.buzzes.length;
  int get pendingNameRequests => nameChangeRequests
      .where((r) => r.status == NameChangeStatus.pending)
      .length;
}

/// Callback type for broadcasting messages to connected WebSocket clients.
typedef BroadcastCallback = void Function(String message);

/// Game state notifier using Riverpod.
class GameStateNotifier extends StateNotifier<GameStateModel> {
  Timer? _timerHandle;
  BroadcastCallback? _broadcastCallback;

  GameStateNotifier() : super(GameStateModel.initial());

  /// Public getter for the current state (avoids protected access from outside).
  GameStateModel get currentState => state;

  /// Set the broadcast callback (called by the server).
  void setBroadcastCallback(BroadcastCallback callback) {
    _broadcastCallback = callback;
  }

  // ─── Server ─────────────────────────────────────────────

  void setServerRunning(bool running, {String? joinUrl}) {
    state = state.copyWith(serverRunning: running, joinUrl: joinUrl);
  }

  // ─── Player Management ──────────────────────────────────

  /// Add a player. Returns error message or null on success.
  String? addPlayer(Player player) {
    if (state.isJoinLocked) {
      return 'Join is currently locked by the admin.';
    }
    if (player.teamName.trim().isEmpty) {
      return 'Team name cannot be empty.';
    }
    if (player.teamName.length > AppConstants.maxTeamNameLength) {
      return 'Team name must be ${AppConstants.maxTeamNameLength} characters or less.';
    }
    final trimmedName = player.teamName.trim();
    final duplicate = state.players.any(
      (p) => p.teamName.toLowerCase() == trimmedName.toLowerCase(),
    );
    if (duplicate) {
      return 'Team name "$trimmedName" is already taken.';
    }

    final newPlayer = Player(
      id: player.id,
      teamName: trimmedName,
      joinedAt: player.joinedAt,
    );
    state = state.copyWith(players: [...state.players, newPlayer]);
    _broadcastPlayerList();
    return null;
  }

  void removePlayer(String playerId) {
    state = state.copyWith(
      players: state.players.where((p) => p.id != playerId).toList(),
    );
    _broadcastPlayerList();
  }

  void setPlayerOnline(String playerId, bool online) {
    final updated = state.players.map((p) {
      if (p.id == playerId) {
        return p.copyWith(isOnline: online);
      }
      return p;
    }).toList();
    state = state.copyWith(players: updated);
    _broadcastPlayerList();
  }

  void clearAllPlayers() {
    state = state.copyWith(players: []);
    _broadcastPlayerList();
  }

  void toggleJoinLock() {
    state = state.copyWith(isJoinLocked: !state.isJoinLocked);
  }

  // ─── Buzzer Round Control ───────────────────────────────

  void openBuzzer() {
    if (state.currentRound.state != RoundState.idle &&
        state.currentRound.state != RoundState.closed) {
      return;
    }

    final round = state.currentRound.copyWith(
      state: RoundState.open,
      openedAt: DateTime.now(),
      buzzes: [],
    );

    // Reset buzz state on all players
    final players = state.players.map((p) {
      return p.copyWith(hasBuzzed: false, buzzRank: null, buzzTime: null);
    }).toList();

    state = state.copyWith(currentRound: round, players: players);
    _broadcastRoundState();
    _broadcastPlayerList();
  }

  void closeBuzzer() {
    if (state.currentRound.state != RoundState.open) return;

    final round = state.currentRound.copyWith(
      state: RoundState.closed,
      closedAt: DateTime.now(),
    );
    state = state.copyWith(currentRound: round);
    stopTimer();
    _broadcastRoundState();
  }

  void resetRound() {
    final round = Round(number: state.currentRound.number);
    final players = state.players.map((p) {
      return p.copyWith(hasBuzzed: false, buzzRank: null, buzzTime: null);
    }).toList();

    state = state.copyWith(
      currentRound: round,
      players: players,
      timerRemaining: state.timerDuration,
      timerRunning: false,
    );
    _timerHandle?.cancel();
    _broadcastRoundState();
    _broadcastPlayerList();
  }

  void nextRound() {
    // Save current round to history
    final history = [...state.roundHistory, state.currentRound];
    final nextRoundNumber = state.currentRound.number + 1;

    final newRound = Round(number: nextRoundNumber);
    final players = state.players.map((p) {
      return p.copyWith(hasBuzzed: false, buzzRank: null, buzzTime: null);
    }).toList();

    state = state.copyWith(
      currentRound: newRound,
      roundHistory: history,
      players: players,
      timerRemaining: state.timerDuration,
      timerRunning: false,
    );
    _timerHandle?.cancel();
    _broadcastRoundState();
    _broadcastPlayerList();
  }

  /// Record a buzz. Returns the rank or null if rejected.
  int? recordBuzz(String playerId) {
    if (state.currentRound.state != RoundState.open) return null;

    // Check if player already buzzed
    final player = state.players.firstWhere(
      (p) => p.id == playerId,
      orElse: () => Player(id: '', teamName: '', joinedAt: DateTime.now()),
    );
    if (player.id.isEmpty || player.hasBuzzed) return null;

    final now = DateTime.now();
    final rank = state.currentRound.buzzes.length + 1;
    final responseTime = state.currentRound.openedAt != null
        ? now.difference(state.currentRound.openedAt!)
        : Duration.zero;

    final buzz = BuzzRecord(
      playerId: playerId,
      teamName: player.teamName,
      rank: rank,
      responseTime: responseTime,
      timestamp: now,
    );

    final updatedRound = state.currentRound.copyWith(
      buzzes: [...state.currentRound.buzzes, buzz],
    );

    final updatedPlayers = state.players.map((p) {
      if (p.id == playerId) {
        return p.copyWith(hasBuzzed: true, buzzRank: rank, buzzTime: now);
      }
      return p;
    }).toList();

    state = state.copyWith(currentRound: updatedRound, players: updatedPlayers);
    _broadcastPlayerList();
    return rank;
  }

  // ─── Timer ──────────────────────────────────────────────

  void setTimerDuration(int seconds) {
    state = state.copyWith(timerDuration: seconds, timerRemaining: seconds);
  }

  void startTimer() {
    if (state.timerRunning) return;

    // Open buzzer if not already open
    if (state.currentRound.state != RoundState.open) {
      openBuzzer();
    }

    state = state.copyWith(timerRunning: true);
    _timerHandle?.cancel();
    _timerHandle = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.timerRemaining <= 1) {
        state = state.copyWith(timerRemaining: 0, timerRunning: false);
        _timerHandle?.cancel();
        closeBuzzer();
        _broadcastTimerUpdate();
        return;
      }
      state = state.copyWith(timerRemaining: state.timerRemaining - 1);
      _broadcastTimerUpdate();
    });
  }

  void stopTimer() {
    _timerHandle?.cancel();
    state = state.copyWith(timerRunning: false);
    _broadcastTimerUpdate();
  }

  // ─── Name Change Requests ──────────────────────────────

  void addNameChangeRequest(NameChangeRequest request) {
    // Validate
    if (request.newName.trim().isEmpty) return;
    if (request.newName.length > AppConstants.maxTeamNameLength) return;

    // Check for duplicate name
    final duplicate = state.players.any(
      (p) =>
          p.teamName.toLowerCase() == request.newName.trim().toLowerCase() &&
          p.id != request.playerId,
    );
    if (duplicate) return;

    // Check if player already has a pending request
    final existing = state.nameChangeRequests.any(
      (r) =>
          r.playerId == request.playerId &&
          r.status == NameChangeStatus.pending,
    );
    if (existing) return;

    state = state.copyWith(
      nameChangeRequests: [...state.nameChangeRequests, request],
    );
  }

  void approveNameChange(int index) {
    if (index >= state.nameChangeRequests.length) return;
    final request = state.nameChangeRequests[index];

    // Update the player's name
    final updatedPlayers = state.players.map((p) {
      if (p.id == request.playerId) {
        return p.copyWith(teamName: request.newName.trim());
      }
      return p;
    }).toList();

    final updatedRequests = List<NameChangeRequest>.from(
      state.nameChangeRequests,
    );
    updatedRequests[index].status = NameChangeStatus.approved;

    state = state.copyWith(
      players: updatedPlayers,
      nameChangeRequests: updatedRequests,
    );
    _broadcastPlayerList();
  }

  void denyNameChange(int index) {
    if (index >= state.nameChangeRequests.length) return;
    final updatedRequests = List<NameChangeRequest>.from(
      state.nameChangeRequests,
    );
    updatedRequests[index].status = NameChangeStatus.denied;
    state = state.copyWith(nameChangeRequests: updatedRequests);
  }

  // ─── Sound ─────────────────────────────────────────────

  void toggleSound() {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
  }

  // ─── Broadcasts ────────────────────────────────────────

  void _broadcastPlayerList() {
    _broadcast(
      '{"type":"${AppConstants.wsPlayerListUpdate}","players":${_playersJson()}}',
    );
  }

  void _broadcastRoundState() {
    _broadcast(
      '{"type":"${AppConstants.wsRoundStateChange}",'
      '"round":${state.currentRound.number},'
      '"state":"${state.currentRound.state.name}"}',
    );
  }

  void _broadcastTimerUpdate() {
    _broadcast(
      '{"type":"${AppConstants.wsTimerUpdate}",'
      '"remaining":${state.timerRemaining},'
      '"running":${state.timerRunning}}',
    );
  }

  void _broadcast(String message) {
    _broadcastCallback?.call(message);
  }

  String _playersJson() {
    final list = state.players
        .map(
          (p) =>
              '{"id":"${p.id}","teamName":"${p.teamName}","isOnline":${p.isOnline},"hasBuzzed":${p.hasBuzzed},"buzzRank":${p.buzzRank ?? 'null'}}',
        )
        .join(',');
    return '[$list]';
  }

  // ─── Export ────────────────────────────────────────────

  /// For CSV/JSON export: all rounds including current.
  List<Round> get allRounds => [...state.roundHistory, state.currentRound];

  @override
  void dispose() {
    _timerHandle?.cancel();
    super.dispose();
  }
}

/// Riverpod provider for the game state.
final gameStateProvider =
    StateNotifierProvider<GameStateNotifier, GameStateModel>(
      (ref) => GameStateNotifier(),
    );
