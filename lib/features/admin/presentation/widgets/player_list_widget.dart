import 'package:flutter/material.dart';
import 'package:zen_buzzer_app/core/models/player.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';

/// Displays the live list of connected players.
class PlayerListWidget extends StatelessWidget {
  final List<Player> players;
  final bool isLocked;
  final ValueChanged<String> onRemove;
  final VoidCallback onToggleLock;
  final VoidCallback onClearAll;

  const PlayerListWidget({
    super.key,
    required this.players,
    required this.isLocked,
    required this.onRemove,
    required this.onToggleLock,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Row(
              children: [
                const Text(
                  'PLAYERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${players.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentGold,
                    ),
                  ),
                ),
                const Spacer(),
                // Lock button
                IconButton(
                  icon: Icon(
                    isLocked ? Icons.lock : Icons.lock_open,
                    size: 18,
                    color: isLocked
                        ? AppColors.accentGold
                        : AppColors.textMuted,
                  ),
                  tooltip: isLocked ? 'Unlock Joining' : 'Lock Joining',
                  onPressed: onToggleLock,
                ),
                // Clear button
                if (players.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    tooltip: 'Remove All',
                    onPressed: () => _confirmClearAll(context),
                  ),
              ],
            ),
          ),

          if (isLocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: AppColors.accentGold.withValues(alpha: 0.08),
              child: const Text(
                '🔒 Joining is locked',
                style: TextStyle(fontSize: 12, color: AppColors.accentGold),
              ),
            ),

          // Player list
          if (players.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No players yet. Share the QR code to invite players.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: players.length,
              separatorBuilder: (context2, i2) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final player = players[index];
                return _PlayerTile(
                  player: player,
                  index: index + 1,
                  onRemove: () => onRemove(player.id),
                );
              },
            ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove all players?'),
        content: const Text(
          'This will disconnect all players from the session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onClearAll();
            },
            child: const Text(
              'Remove All',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  final Player player;
  final int index;
  final VoidCallback onRemove;

  const _PlayerTile({
    required this.player,
    required this.index,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Index
          SizedBox(
            width: 24,
            child: Text(
              '$index',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontFamily: 'monospace',
              ),
            ),
          ),
          // Online indicator
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: player.isOnline ? AppColors.success : AppColors.danger,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          // Team name
          Expanded(
            child: Text(
              player.teamName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          // Buzz status
          if (player.hasBuzzed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentGold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '#${player.buzzRank}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentGold,
                ),
              ),
            ),
          const SizedBox(width: 8),
          // Remove button
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
