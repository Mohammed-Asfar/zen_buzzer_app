import 'package:flutter/material.dart';
import 'package:zen_buzzer_app/core/models/name_change_request.dart';
import 'package:zen_buzzer_app/core/theme/app_colors.dart';

/// Panel showing pending name change requests.
class NameRequestsPanel extends StatelessWidget {
  final List<NameChangeRequest> requests;
  final ValueChanged<int> onApprove;
  final ValueChanged<int> onDeny;

  const NameRequestsPanel({
    super.key,
    required this.requests,
    required this.onApprove,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    final pendingRequests = <int>[];
    for (int i = 0; i < requests.length; i++) {
      if (requests[i].status == NameChangeStatus.pending) {
        pendingRequests.add(i);
      }
    }

    if (pendingRequests.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                const Text(
                  'NAME REQUESTS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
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
                    color: AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${pendingRequests.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...pendingRequests.map((index) {
            final request = requests[index];
            return _RequestTile(
              request: request,
              onApprove: () => onApprove(index),
              onDeny: () => onDeny(index),
            );
          }),
        ],
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final NameChangeRequest request;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  const _RequestTile({
    required this.request,
    required this.onApprove,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13),
                children: [
                  TextSpan(
                    text: request.oldName,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const TextSpan(
                    text: ' → ',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  TextSpan(
                    text: request.newName,
                    style: const TextStyle(
                      color: AppColors.accentGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDeny,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.close, size: 16, color: AppColors.danger),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onApprove,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.check,
                size: 16,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
