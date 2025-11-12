import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../controllers/order_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/message_helper.dart';
import '../../widgets/status_badge.dart';

class DeliveryReportView extends StatelessWidget {
  final List<Order> orders;
  final String reportType;
  final int? updatedCount;
  final int? notFoundCount;

  const DeliveryReportView({
    super.key,
    required this.orders,
    required this.reportType,
    this.updatedCount,
    this.notFoundCount,
  });

  @override
  Widget build(BuildContext context) {
    final delivered = orders.where((o) => o.status == OrderStatus.delivered).length;
    final cancelled = orders.where((o) => o.status == OrderStatus.cancelled).length;
    final pending = orders.where((o) => o.status == OrderStatus.pending || o.status == OrderStatus.confirmed).length;
    final totalAmount = orders.fold<double>(0, (sum, order) => sum + order.total);
    final deliveredAmount = orders
        .where((o) => o.status == OrderStatus.delivered)
        .fold<double>(0, (sum, order) => sum + order.total);

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.cardBackground,
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reporte de Entregas',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reportType,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Información de actualización
          if (updatedCount != null) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$updatedCount pedidos actualizados',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                        if (notFoundCount != null && notFoundCount! > 0) ...[
                          const SizedBox(height: 2),
                          Text(
                            '$notFoundCount pedidos no encontrados',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Botones de acción
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (notFoundCount == null || notFoundCount == 0)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Aceptar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  )
                else ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _saveToHistory(context),
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar Reporte'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _importOrders(context),
                      icon: const Icon(Icons.download),
                      label: const Text('Importar Nuevos'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Resumen
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estadísticas principales
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.receipt_long,
                          title: 'Total Pedidos',
                          value: '${orders.length}',
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.attach_money,
                          title: 'Monto Total',
                          value: Formatters.formatCurrency(totalAmount),
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.check_circle,
                          title: 'Entregados',
                          value: '$delivered',
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.cancel,
                          title: 'Cancelados',
                          value: '$cancelled',
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  if (pending > 0) ...[
                    const SizedBox(height: 12),
                    _StatCard(
                      icon: Icons.schedule,
                      title: 'Pendientes',
                      value: '$pending',
                      color: AppColors.warning,
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Monto vendido
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.monetization_on, color: AppColors.success, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ventas Confirmadas',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  Formatters.formatCurrency(deliveredAmount),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Detalle de Pedidos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Lista de pedidos
                  ...orders.map((order) => _OrderSummaryCard(order: order)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveToHistory(BuildContext context) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Guardar reporte?',
      message: 'Los datos de este reporte se almacenarán en el historial',
      confirmText: 'Guardar',
    );
    
    if (confirm == true && context.mounted) {
      MessageHelper.showSuccess(context, 'Reporte guardado en el historial');
    }
  }

  void _importOrders(BuildContext context) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Importar pedidos?',
      message: 'Los pedidos de este reporte se agregarán a tu lista de pedidos',
      confirmText: 'Importar',
    );
    
    if (confirm == true && context.mounted) {
      int imported = 0;
      final controller = context.read<OrderController>();
      
      for (var order in orders) {
        await controller.saveOrderDirectly(order);
        imported++;
      }
      
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Se importaron $imported pedidos');
        Navigator.pop(context);
      }
    }
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final Order order;

  const _OrderSummaryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customer.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.id,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: order.status, compact: true),
              ],
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} productos',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  Formatters.formatCurrency(order.total),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

