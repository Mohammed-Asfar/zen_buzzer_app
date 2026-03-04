import 'package:flutter/material.dart';
import 'package:zen_buzzer_app/core/models/round.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';

/// Row of buzzer round control buttons.
class BuzzerControls extends StatelessWidget {
  final RoundState roundState;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onReset;
  final VoidCallback onNext;

  const BuzzerControls({
    super.key,
    required this.roundState,
    required this.onOpen,
    required this.onClose,
    required this.onReset,
    required this.onNext,
  });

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
          const Text(
            'BUZZER CONTROLS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ControlButton(
                  icon: Icons.play_arrow_rounded,
                  label: 'Open',
                  color: AppColors.success,
                  onPressed: roundState != RoundState.open ? onOpen : null,
                  isActive: roundState == RoundState.open,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ControlButton(
                  icon: Icons.stop_rounded,
                  label: 'Close',
                  color: AppColors.danger,
                  onPressed: roundState == RoundState.open ? onClose : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ControlButton(
                  icon: Icons.refresh_rounded,
                  label: 'Reset',
                  color: AppColors.warning,
                  onPressed: onReset,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ControlButton(
                  icon: Icons.skip_next_rounded,
                  label: 'Next',
                  color: AppColors.accentGold,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool isActive;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? color.withValues(alpha: 0.15) : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? color.withValues(alpha: 0.5)
                  : onPressed != null
                  ? AppColors.borderLight
                  : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: onPressed != null || isActive
                    ? color
                    : AppColors.textMuted.withValues(alpha: 0.4),
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: onPressed != null || isActive
                      ? color
                      : AppColors.textMuted.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
