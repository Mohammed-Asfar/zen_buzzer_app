import 'package:flutter/material.dart';
import 'package:zen_buzzer_app/core/models/round.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';

/// Timer widget for round countdown.
class TimerWidget extends StatelessWidget {
  final int duration;
  final int remaining;
  final bool isRunning;
  final RoundState roundState;
  final ValueChanged<int> onSetDuration;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const TimerWidget({
    super.key,
    required this.duration,
    required this.remaining,
    required this.isRunning,
    required this.roundState,
    required this.onSetDuration,
    required this.onStart,
    required this.onStop,
  });

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    if (mins > 0) {
      return '$mins:${secs.toString().padLeft(2, '0')}';
    }
    return '${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'TIMER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(remaining),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: isRunning && remaining <= 5
                      ? AppColors.danger
                      : AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Duration presets
          Row(
            children: [
              for (final preset in [10, 15, 20, 30, 45, 60]) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: isRunning ? null : () => onSetDuration(preset),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: duration == preset
                            ? AppColors.accentGold.withValues(alpha: 0.15)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: duration == preset
                              ? AppColors.accentGold.withValues(alpha: 0.4)
                              : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${preset}s',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: duration == preset
                                ? AppColors.accentGold
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (preset != 60) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Start/Stop button
          SizedBox(
            width: double.infinity,
            child: isRunning
                ? OutlinedButton.icon(
                    onPressed: onStop,
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: const Text('Stop Timer'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.timer_outlined, size: 18),
                    label: Text('Start Timer (${_formatTime(duration)})'),
                  ),
          ),
        ],
      ),
    );
  }
}
