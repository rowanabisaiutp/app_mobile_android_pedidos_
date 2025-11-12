import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cash_register_controller.dart';
import '../../models/cash_closing.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/message_helper.dart';
import '../../widgets/empty_state.dart';
import 'sales_detail_view.dart';

class CashHistoryView extends StatelessWidget {
  const CashHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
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
                const Text(
                  'Historial de Cortes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<CashRegisterController>(
              builder: (context, controller, child) {
                if (controller.closings.isEmpty) {
                  return const EmptyState(
                    icon: Icons.history,
                    title: 'Sin historial',
                    message: 'No hay cortes de caja registrados',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.closings.length,
                  itemBuilder: (context, index) => _ClosingCard(
                    closing: controller.closings[index],
                    onDelete: () => _deleteClosing(context, controller, controller.closings[index].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _deleteClosing(BuildContext context, CashRegisterController controller, String closingId) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Eliminar historial?',
      message: 'Se eliminarán todos los pedidos asociados a este corte. Esta acción no se puede deshacer.',
      confirmText: 'Eliminar',
    );
    if (confirm == true) {
      await controller.deleteClosing(closingId);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Historial eliminado correctamente');
      }
    }
  }
}

class _ClosingCard extends StatelessWidget {
  final CashClosing closing;
  final VoidCallback onDelete;
  const _ClosingCard({required this.closing, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDifferencePositive = closing.difference >= 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showSalesDetail(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      Formatters.formatDate(closing.date),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Text(
                        '${closing.totalOrders} pedidos',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: AppColors.error,
                      onPressed: onDelete,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.visibility,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _InfoColumn(
                    label: 'Inicial',
                    value: Formatters.formatCurrency(closing.initialAmount),
                    color: AppColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: _InfoColumn(
                    label: 'Ventas',
                    value: Formatters.formatCurrency(closing.sales),
                    color: AppColors.success,
                  ),
                ),
                Expanded(
                  child: _InfoColumn(
                    label: 'Final',
                    value: Formatters.formatCurrency(closing.finalAmount),
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isDifferencePositive ? AppColors.success : AppColors.error).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDifferencePositive ? AppColors.success : AppColors.error,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isDifferencePositive ? Icons.trending_up : Icons.trending_down,
                        color: isDifferencePositive ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isDifferencePositive ? 'Sobrante' : 'Faltante',
                        style: TextStyle(
                          color: isDifferencePositive ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    Formatters.formatCurrency(closing.difference.abs()),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDifferencePositive ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showSalesDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SalesDetailView(closing: closing),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

