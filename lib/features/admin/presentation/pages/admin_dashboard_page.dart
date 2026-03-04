import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:zen_buzzer_app/core/constants.dart';
import 'package:zen_buzzer_app/core/models/round.dart';
import 'package:zen_buzzer_app/core/providers/game_state.dart';
import 'package:zen_buzzer_app/core/server/buzzer_server.dart';
import 'package:zen_buzzer_app/core/server/network_utils.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/buzzer_controls.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/name_requests_panel.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/player_list_widget.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/qr_modal.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/ranking_panel.dart';
import 'package:zen_buzzer_app/features/admin/presentation/widgets/timer_widget.dart';

/// Main admin dashboard page.
class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  BuzzerServer? _server;
  bool _serverStarting = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _startServer();
  }

  Future<void> _startServer() async {
    setState(() => _serverStarting = true);

    final notifier = ref.read(gameStateProvider.notifier);
    _server = BuzzerServer(notifier);

    try {
      await _server!.start();
      final joinUrl = await NetworkUtils.getJoinUrl(AppConstants.serverPort);
      notifier.setServerRunning(true, joinUrl: joinUrl);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start server: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }

    if (mounted) {
      setState(() => _serverStarting = false);
    }
  }

  @override
  void dispose() {
    _server?.stop();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('⚡ '),
            const Text(AppConstants.appName),
            const SizedBox(width: 12),
            _buildRoundBadge(gameState),
          ],
        ),
        actions: [
          // QR button
          IconButton(
            icon: const Icon(Icons.qr_code_2, color: AppColors.accentGold),
            tooltip: 'Show QR Code',
            onPressed: gameState.serverRunning
                ? () => _showQrModal(context, gameState.joinUrl ?? '')
                : null,
          ),
          // Sound toggle
          IconButton(
            icon: Icon(
              gameState.soundEnabled ? Icons.volume_up : Icons.volume_off,
              color: gameState.soundEnabled
                  ? AppColors.accentGold
                  : AppColors.textMuted,
            ),
            tooltip: 'Toggle Sound',
            onPressed: () => ref.read(gameStateProvider.notifier).toggleSound(),
          ),
        ],
      ),
      body: _serverStarting
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.accentGold),
                  SizedBox(height: 16),
                  Text(
                    'Starting server...',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          : _buildBody(gameState),
    );
  }

  Widget _buildBody(GameStateModel gameState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Server status
          if (gameState.serverRunning) _buildServerStatus(gameState),
          const SizedBox(height: 16),

          // Buzzer Controls
          BuzzerControls(
            roundState: gameState.currentRound.state,
            onOpen: () => ref.read(gameStateProvider.notifier).openBuzzer(),
            onClose: () => ref.read(gameStateProvider.notifier).closeBuzzer(),
            onReset: () => ref.read(gameStateProvider.notifier).resetRound(),
            onNext: () => ref.read(gameStateProvider.notifier).nextRound(),
          ),
          const SizedBox(height: 16),

          // Timer
          TimerWidget(
            duration: gameState.timerDuration,
            remaining: gameState.timerRemaining,
            isRunning: gameState.timerRunning,
            roundState: gameState.currentRound.state,
            onSetDuration: (d) =>
                ref.read(gameStateProvider.notifier).setTimerDuration(d),
            onStart: () => ref.read(gameStateProvider.notifier).startTimer(),
            onStop: () => ref.read(gameStateProvider.notifier).stopTimer(),
          ),
          const SizedBox(height: 16),

          // Rankings
          if (gameState.currentRound.buzzes.isNotEmpty) ...[
            RankingPanel(buzzes: gameState.currentRound.buzzes),
            const SizedBox(height: 16),
          ],

          // Player List
          PlayerListWidget(
            players: gameState.players,
            isLocked: gameState.isJoinLocked,
            onRemove: (id) =>
                ref.read(gameStateProvider.notifier).removePlayer(id),
            onToggleLock: () =>
                ref.read(gameStateProvider.notifier).toggleJoinLock(),
            onClearAll: () =>
                ref.read(gameStateProvider.notifier).clearAllPlayers(),
          ),

          // Name Change Requests
          if (gameState.pendingNameRequests > 0) ...[
            const SizedBox(height: 16),
            NameRequestsPanel(
              requests: gameState.nameChangeRequests,
              onApprove: (i) =>
                  ref.read(gameStateProvider.notifier).approveNameChange(i),
              onDeny: (i) =>
                  ref.read(gameStateProvider.notifier).denyNameChange(i),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildServerStatus(GameStateModel gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Server Running',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gameState.joinUrl ?? '—',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${gameState.onlinePlayerCount} online',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundBadge(GameStateModel gameState) {
    final state = gameState.currentRound.state;
    Color bgColor;
    Color textColor;
    String label;

    switch (state) {
      case RoundState.idle:
        bgColor = AppColors.buzzerIdle.withValues(alpha: 0.2);
        textColor = AppColors.buzzerIdle;
        label = 'IDLE';
        break;
      case RoundState.open:
        bgColor = AppColors.buzzerOpen.withValues(alpha: 0.15);
        textColor = AppColors.buzzerOpen;
        label = 'OPEN';
        break;
      case RoundState.closed:
        bgColor = AppColors.buzzerClosed.withValues(alpha: 0.15);
        textColor = AppColors.buzzerClosed;
        label = 'CLOSED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        'R${gameState.currentRound.number} · $label',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  void _showQrModal(BuildContext context, String joinUrl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QrModal(joinUrl: joinUrl),
    );
  }
}
