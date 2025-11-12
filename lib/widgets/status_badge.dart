import 'package:flutter/material.dart';
import '../models/order.dart';
import '../utils/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final bool compact;

  const StatusBadge({super.key, required this.status, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: compact ? 14 : 16, color: config.color),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontWeight: FontWeight.bold,
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig() {
    switch (status) {
      case OrderStatus.pending:
        return _StatusConfig(
          color: AppColors.statusPending,
          label: 'PENDIENTE',
          icon: Icons.schedule,
        );
      case OrderStatus.confirmed:
        return _StatusConfig(
          color: AppColors.statusConfirmed,
          label: 'CONFIRMADO',
          icon: Icons.check_circle_outline,
        );
      case OrderStatus.delivered:
        return _StatusConfig(
          color: AppColors.statusDelivered,
          label: 'ENTREGADO',
          icon: Icons.done_all,
        );
      case OrderStatus.cancelled:
        return _StatusConfig(
          color: AppColors.statusCancelled,
          label: 'CANCELADO',
          icon: Icons.cancel,
        );
    }
  }
}

class _StatusConfig {
  final Color color;
  final String label;
  final IconData icon;

  _StatusConfig({required this.color, required this.label, required this.icon});
}

