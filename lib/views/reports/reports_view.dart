import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/responsive.dart';
import 'qr_scanner_view.dart';
import '../cash/cash_history_view.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  void _scanQR(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QRScannerView()),
    );
    
    if (result != null && result is int) {
      // result es el número de pedidos importados
      print('✅ Se importaron $result pedidos');
    }
  }

  void _showQRDialog(BuildContext context, List<Order> orders) {
    // Convertir pedidos a formato JSON completo
    final ordersData = orders.map((order) => {
      'id': order.id,
      'c': order.customer.name,
      'phone': order.customer.phone,
      'address': order.customer.address,
      'items': order.items.map((item) => {
        'name': item.product.name,
        'qty': item.quantity,
        'price': item.product.price,
      }).toList(),
      't': order.total,
      's': order.status.name,
      'date': order.createdAt.toIso8601String(),
    }).toList();

    final jsonData = jsonEncode({
      'o': ordersData, // orders
      't': orders.fold<double>(0, (sum, order) => sum + order.total), // total
    });

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.qr_code_2, color: AppColors.primary, size: 32),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Código QR de Pedidos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Escanea este código para transferir ${orders.length} pedidos',
                style: TextStyle(color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                child: QrImageView(
                  data: jsonData,
                  version: QrVersions.auto,
                  size: 250,
                  backgroundColor: Colors.white,
                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Total: ${Formatters.formatCurrency(orders.fold<double>(0, (sum, order) => sum + order.total))}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: AppColors.cardBackground,
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reportes de Ventas',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CashHistoryView()),
                  ),
                  icon: const Icon(Icons.history, size: 18),
                  label: const Text('Historial'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<OrderController>(
              builder: (context, controller, child) {
                final orders = controller.orders;
                final totalSales = orders.fold<double>(0, (sum, order) => sum + order.total);
                final completedOrders = orders.where((o) => o.status == OrderStatus.delivered).length;
                final pendingOrders = orders.where((o) => o.status == OrderStatus.pending).length;
                
                return ListView(
                  padding: Responsive.padding(context, all: 16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.monetization_on,
                            title: 'Ventas Totales',
                            value: Formatters.formatCurrency(totalSales),
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.receipt_long,
                            title: 'Total de Pedidos',
                            value: orders.length.toString(),
                            color: AppColors.primary,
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
                            title: 'Pedidos Entregados',
                            value: completedOrders.toString(),
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.schedule,
                            title: 'Pedidos Pendientes',
                            value: pendingOrders.toString(),
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Ventas por Estado',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...OrderStatus.values.map((status) {
                      final statusOrders = orders.where((o) => o.status == status).toList();
                      final statusTotal = statusOrders.fold<double>(0, (sum, o) => sum + o.total);
                      return _StatusSalesCard(
                        status: status,
                        count: statusOrders.length,
                        total: statusTotal,
                      );
                    }),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Detalle de Pedidos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _scanQR(context),
                              icon: const Icon(Icons.qr_code_scanner, size: 18),
                              label: const Text('Escanear'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                            if (orders.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () => _showQRDialog(context, orders),
                                icon: const Icon(Icons.qr_code, size: 18),
                                label: const Text('Generar QR'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  foregroundColor: Colors.black87,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (orders.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'No hay pedidos registrados',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        ),
                      )
                    else
                      _OrdersTable(orders: orders),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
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
        padding: Responsive.padding(context, all: 16),
        child: Column(
          children: [
            Container(
              padding: Responsive.padding(context, all: 12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(Responsive.borderRadius(context, 12)),
              ),
              child: Icon(icon, color: color, size: Responsive.iconSize(context, 28)),
            ),
            SizedBox(height: Responsive.spacing(context, 12)),
            Text(
              title,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 12),
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Responsive.spacing(context, 4)),
            Text(
              value,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 20),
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

class _StatusSalesCard extends StatelessWidget {
  final OrderStatus status;
  final int count;
  final double total;

  const _StatusSalesCard({
    required this.status,
    required this.count,
    required this.total,
  });

  Color _getStatusColor() {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.statusPending;
      case OrderStatus.confirmed:
        return AppColors.statusConfirmed;
      case OrderStatus.delivered:
        return AppColors.statusDelivered;
      case OrderStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }

  String _getStatusLabel() {
    switch (status) {
      case OrderStatus.pending:
        return 'Pendientes';
      case OrderStatus.confirmed:
        return 'Confirmados';
      case OrderStatus.delivered:
        return 'Entregados';
      case OrderStatus.cancelled:
        return 'Cancelados';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getStatusIcon(), color: _getStatusColor()),
        ),
        title: Text(_getStatusLabel(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('$count pedidos', style: TextStyle(color: AppColors.textSecondary)),
        trailing: Text(
          Formatters.formatCurrency(total),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _getStatusColor(),
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline;
      case OrderStatus.delivered:
        return Icons.done_all;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }
}

class _OrdersTable extends StatelessWidget {
  final List<Order> orders;
  const _OrdersTable({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: AppColors.divider),
              ),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Cliente',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Productos',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Total',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ...orders.map((order) => _OrderRow(order: order)),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final Order order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final productsText = order.items.map((item) => '${item.product.name} (x${item.quantity})').join(', ');
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider.withOpacity(0.5)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customer.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.formatDateShort(order.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              productsText,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              Formatters.formatCurrency(order.total),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.accent,
                fontSize: 14,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

