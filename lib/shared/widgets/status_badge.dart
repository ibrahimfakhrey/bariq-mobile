import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

enum TransactionStatus {
  pending,
  confirmed,
  completed,
  cancelled,
  overdue,
}

class StatusBadge extends StatelessWidget {
  final TransactionStatus status;
  final bool showIcon;

  const StatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: AppSpacing.borderRadiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              _getIcon(),
              size: 14,
              color: _getTextColor(),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            _getLabel(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getTextColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (status) {
      case TransactionStatus.pending:
        return AppColors.statusPending.withOpacity(0.1);
      case TransactionStatus.confirmed:
        return AppColors.statusConfirmed.withOpacity(0.1);
      case TransactionStatus.completed:
        return AppColors.statusCompleted.withOpacity(0.1);
      case TransactionStatus.cancelled:
        return AppColors.statusCancelled.withOpacity(0.1);
      case TransactionStatus.overdue:
        return AppColors.statusOverdue.withOpacity(0.1);
    }
  }

  Color _getTextColor() {
    switch (status) {
      case TransactionStatus.pending:
        return AppColors.statusPending;
      case TransactionStatus.confirmed:
        return AppColors.statusConfirmed;
      case TransactionStatus.completed:
        return AppColors.statusCompleted;
      case TransactionStatus.cancelled:
        return AppColors.statusCancelled;
      case TransactionStatus.overdue:
        return AppColors.statusOverdue;
    }
  }

  IconData _getIcon() {
    switch (status) {
      case TransactionStatus.pending:
        return Icons.access_time_rounded;
      case TransactionStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case TransactionStatus.completed:
        return Icons.check_circle_rounded;
      case TransactionStatus.cancelled:
        return Icons.cancel_rounded;
      case TransactionStatus.overdue:
        return Icons.warning_rounded;
    }
  }

  String _getLabel() {
    switch (status) {
      case TransactionStatus.pending:
        return 'قيد الانتظار';
      case TransactionStatus.confirmed:
        return 'مؤكدة';
      case TransactionStatus.completed:
        return 'مكتملة';
      case TransactionStatus.cancelled:
        return 'ملغاة';
      case TransactionStatus.overdue:
        return 'متأخرة';
    }
  }
}
