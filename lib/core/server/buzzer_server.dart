import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:uuid/uuid.dart';
import 'package:zen_buzzer_app/core/constants.dart';
import 'package:zen_buzzer_app/core/models/name_change_request.dart';
import 'package:zen_buzzer_app/core/models/player.dart';
import 'package:zen_buzzer_app/core/providers/game_state.dart';

/// Embedded HTTP + WebSocket server for ZenBuzzer.
class BuzzerServer {
  HttpServer? _server;
  final GameStateNotifier _gameState;
  final Map<String, WebSocket> _clients = {};
  final _uuid = const Uuid();

  // Cached player web files
  String? _indexHtml;
  String? _stylesCss;
  String? _appJs;

  BuzzerServer(this._gameState) {
    _gameState.setBroadcastCallback(_broadcast);
  }

  bool get isRunning => _server != null;

  /// Start the server on the given port.
  Future<void> start({int port = AppConstants.serverPort}) async {
    if (_server != null) return;

    // Load the player web interface assets
    await _loadAssets();

    final router = Router();

    // Serve player web interface
    router.get('/', _handleIndex);
    router.get('/styles.css', _handleStyles);
    router.get('/app.js', _handleAppJs);

    // API endpoints
    router.get('/api/state', _handleGetState);

    // Create a shelf Handler
    final handler = const shelf.Pipeline()
        .addMiddleware(shelf.logRequests())
        .addHandler(router.call);

    // Start the HTTP server
    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);

    // Listen for WebSocket upgrades on /ws
    _server!.defaultResponseHeaders.add('Access-Control-Allow-Origin', '*');

    // Handle raw HTTP requests to check for WebSocket upgrades
    _server!.transform(
      StreamTransformer.fromHandlers(
        handleData: (HttpRequest request, EventSink<HttpRequest> sink) {
          if (request.uri.path == '/ws') {
            _handleWebSocket(request);
          } else {
            sink.add(request);
          }
        },
      ),
    );
  }

  /// Stop the server.
  Future<void> stop() async {
    // Close all WebSocket connections
    for (final ws in _clients.values) {
      await ws.close();
    }
    _clients.clear();
    await _server?.close(force: true);
    _server = null;
  }

  // ─── Asset Loading ─────────────────────────────────────

  Future<void> _loadAssets() async {
    _indexHtml = await rootBundle.loadString('assets/player_web/index.html');
    _stylesCss = await rootBundle.loadString('assets/player_web/styles.css');
    _appJs = await rootBundle.loadString('assets/player_web/app.js');
  }

  // ─── HTTP Handlers ─────────────────────────────────────

  shelf.Response _handleIndex(shelf.Request request) {
    return shelf.Response.ok(
      _indexHtml ?? '<h1>Loading...</h1>',
      headers: {'Content-Type': 'text/html'},
    );
  }

  shelf.Response _handleStyles(shelf.Request request) {
    return shelf.Response.ok(
      _stylesCss ?? '',
      headers: {'Content-Type': 'text/css'},
    );
  }

  shelf.Response _handleAppJs(shelf.Request request) {
    return shelf.Response.ok(
      _appJs ?? '',
      headers: {'Content-Type': 'application/javascript'},
    );
  }

  shelf.Response _handleGetState(shelf.Request request) {
    final state = _gameState.currentState;
    final data = {
      'round': state.currentRound.number,
      'roundState': state.currentRound.state.name,
      'playerCount': state.players.length,
    };
    return shelf.Response.ok(
      jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  }

  // ─── WebSocket Handler ─────────────────────────────────

  Future<void> _handleWebSocket(HttpRequest request) async {
    try {
      final socket = await WebSocketTransformer.upgrade(request);
      final clientId = _uuid.v4();
      _clients[clientId] = socket;

      // Send initial state
      socket.add(
        jsonEncode({
          'type': AppConstants.wsStateUpdate,
          'round': _gameState.currentState.currentRound.number,
          'roundState': _gameState.currentState.currentRound.state.name,
          'timerRemaining': _gameState.currentState.timerRemaining,
          'timerRunning': _gameState.currentState.timerRunning,
        }),
      );

      socket.listen(
        (data) => _handleMessage(clientId, data.toString()),
        onDone: () => _onClientDisconnected(clientId),
        onError: (_) => _onClientDisconnected(clientId),
      );
    } catch (e) {
      // Failed to upgrade to WebSocket
    }
  }

  void _handleMessage(String clientId, String rawData) {
    try {
      final data = jsonDecode(rawData) as Map<String, dynamic>;
      final type = data['type'] as String?;

      switch (type) {
        case AppConstants.wsJoin:
          _handleJoin(clientId, data);
          break;
        case AppConstants.wsBuzz:
          _handleBuzz(clientId);
          break;
        case AppConstants.wsNameChangeRequest:
          _handleNameChangeRequest(clientId, data);
          break;
      }
    } catch (e) {
      _sendTo(
        clientId,
        jsonEncode({
          'type': AppConstants.wsError,
          'message': 'Invalid message format',
        }),
      );
    }
  }

  void _handleJoin(String clientId, Map<String, dynamic> data) {
    final teamName = (data['teamName'] as String?)?.trim() ?? '';

    final player = Player(
      id: clientId,
      teamName: teamName,
      joinedAt: DateTime.now(),
    );

    final error = _gameState.addPlayer(player);

    if (error != null) {
      _sendTo(
        clientId,
        jsonEncode({
          'type': AppConstants.wsJoinResponse,
          'success': false,
          'error': error,
        }),
      );
    } else {
      _sendTo(
        clientId,
        jsonEncode({
          'type': AppConstants.wsJoinResponse,
          'success': true,
          'playerId': clientId,
          'teamName': teamName.trim(),
          'round': _gameState.currentState.currentRound.number,
          'roundState': _gameState.currentState.currentRound.state.name,
        }),
      );
    }
  }

  void _handleBuzz(String clientId) {
    final rank = _gameState.recordBuzz(clientId);

    if (rank != null) {
      _sendTo(
        clientId,
        jsonEncode({'type': AppConstants.wsBuzzConfirm, 'rank': rank}),
      );

      // Broadcast updated rankings to all clients
      _broadcast(
        jsonEncode({
          'type': AppConstants.wsRankUpdate,
          'buzzes': _gameState.currentState.currentRound.buzzes
              .map((b) => {'teamName': b.teamName, 'rank': b.rank})
              .toList(),
        }),
      );
    } else {
      _sendTo(
        clientId,
        jsonEncode({
          'type': AppConstants.wsError,
          'message':
              'Buzz rejected - round may be closed or you already buzzed.',
        }),
      );
    }
  }

  void _handleNameChangeRequest(String clientId, Map<String, dynamic> data) {
    final newName = (data['newName'] as String?)?.trim() ?? '';
    final player = _gameState.currentState.players.firstWhere(
      (p) => p.id == clientId,
      orElse: () => Player(id: '', teamName: '', joinedAt: DateTime.now()),
    );
    if (player.id.isEmpty) return;

    final request = NameChangeRequest(
      playerId: clientId,
      oldName: player.teamName,
      newName: newName,
    );
    _gameState.addNameChangeRequest(request);

    _sendTo(
      clientId,
      jsonEncode({
        'type': AppConstants.wsNameChangeResponse,
        'status': 'pending',
        'message': 'Your name change request has been sent to the admin.',
      }),
    );
  }

  void _onClientDisconnected(String clientId) {
    _clients.remove(clientId);
    _gameState.setPlayerOnline(clientId, false);
  }

  // ─── Messaging ─────────────────────────────────────────

  void _sendTo(String clientId, String message) {
    final ws = _clients[clientId];
    if (ws != null) {
      try {
        ws.add(message);
      } catch (_) {
        _clients.remove(clientId);
      }
    }
  }

  void _broadcast(String message) {
    final disconnected = <String>[];
    for (final entry in _clients.entries) {
      try {
        entry.value.add(message);
      } catch (_) {
        disconnected.add(entry.key);
      }
    }
    for (final id in disconnected) {
      _clients.remove(id);
      _gameState.setPlayerOnline(id, false);
    }
  }

  /// Send a message to a specific player (used for name change responses).
  void sendToPlayer(String playerId, String message) {
    _sendTo(playerId, message);
  }
}
