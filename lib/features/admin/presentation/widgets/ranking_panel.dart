import 'package:flutter/material.dart';
import 'package:zen_buzzer_app/core/models/round.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';

/// Displays the ranking of buzzes for the current round.
class RankingPanel extends StatelessWidget {
  final List<BuzzRecord> buzzes;

  const RankingPanel({super.key, required this.buzzes});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              'RANKINGS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 1.5,
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: buzzes.length,
            separatorBuilder: (context2, i2) =>
                const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final buzz = buzzes[index];
              return _RankTile(buzz: buzz);
            },
          ),
        ],
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  final BuzzRecord buzz;

  const _RankTile({required this.buzz});

  @override
  Widget build(BuildContext context) {
    final isFirst = buzz.rank == 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isFirst
                  ? AppColors.accentGold.withValues(alpha: 0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isFirst
                    ? AppColors.accentGold.withValues(alpha: 0.4)
                    : AppColors.border,
              ),
            ),
            child: Center(
              child: Text(
                '${buzz.rank}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isFirst ? AppColors.accentGold : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Team name
          Expanded(
            child: Text(
              buzz.teamName,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isFirst ? FontWeight.w700 : FontWeight.w500,
                color: isFirst ? AppColors.accentGold : AppColors.textPrimary,
              ),
            ),
          ),
          // Response time
          Text(
            '${buzz.responseTime.inMilliseconds}ms',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
