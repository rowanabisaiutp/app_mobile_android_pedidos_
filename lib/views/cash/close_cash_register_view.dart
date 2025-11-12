import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cash_register_controller.dart';
import '../../controllers/order_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/message_helper.dart';
import '../../utils/responsive.dart';

class CloseCashRegisterView extends StatefulWidget {
  const CloseCashRegisterView({super.key});

  @override
  State<CloseCashRegisterView> createState() => _CloseCashRegisterViewState();
}

class _CloseCashRegisterViewState extends State<CloseCashRegisterView> {

  void _closeRegister() async {
    final orderController = context.read<OrderController>();
    final cashController = context.read<CashRegisterController>();
    final register = cashController.currentRegister;
    
    if (register == null) return;
    
    final totalSales = orderController.orders.fold<double>(0, (sum, order) => sum + order.total);
    final totalOrders = orderController.orders.length;
    final expectedAmount = register.initialAmount + totalSales;

    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Cerrar caja?',
      message: 'Se guardará el corte de caja con todas las ventas del día',
      confirmText: 'Cerrar Caja',
    );

    if (confirm == true) {
      cashController.setOrderController(orderController);
      await cashController.closeRegister(expectedAmount, totalSales, totalOrders);
      if (mounted) {
        Navigator.pop(context);
        MessageHelper.showSuccess(context, 'Caja cerrada, corte guardado y ventas limpiadas');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cashController = context.watch<CashRegisterController>();
    final orderController = context.watch<OrderController>();
    final register = cashController.currentRegister;

    if (register == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cerrar Caja')),
        body: const Center(child: Text('No hay caja abierta', style: TextStyle(color: Colors.white))),
      );
    }

    final totalSales = orderController.orders.fold<double>(0, (sum, order) => sum + order.total);
    final expectedAmount = register.initialAmount + totalSales;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: AppColors.cardBackground,
              padding: const EdgeInsets.all(16),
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
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Cierre de Caja',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: Responsive.padding(context, all: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      // Resumen en grid 2x2
                      Row(
                        children: [
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.calendar_today,
                              title: 'Apertura',
                              value: Formatters.formatDate(register.openedAt),
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.attach_money,
                              title: 'Inicial',
                              value: Formatters.formatCurrency(register.initialAmount),
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.trending_up,
                              title: 'Ventas',
                              value: Formatters.formatCurrency(totalSales),
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.calculate,
                              title: 'Esperado',
                              value: Formatters.formatCurrency(expectedAmount),
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            // Bottom button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _closeRegister,
                    icon: const Icon(Icons.lock, color: Colors.white),
                    label: const Text(
                      'Cerrar Caja',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoCard({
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

