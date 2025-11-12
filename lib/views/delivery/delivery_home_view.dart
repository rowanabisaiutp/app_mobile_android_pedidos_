import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../controllers/user_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/message_helper.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../orders/order_detail_view.dart';
import '../reports/qr_scanner_view.dart';

class DeliveryHomeView extends StatefulWidget {
  const DeliveryHomeView({super.key});

  @override
  State<DeliveryHomeView> createState() => _DeliveryHomeViewState();
}

class _DeliveryHomeViewState extends State<DeliveryHomeView> {
  OrderStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pedidos - Entregas', style: TextStyle(fontSize: 16)),
            Text(
              userController.currentUser?.getRoleLabel() ?? '',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Escanear QR',
            onPressed: () => _scanQR(context),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: 'Generar QR',
            onPressed: () => _generateQR(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cambiar Rol',
            onPressed: () => _logout(context),
          ),
          PopupMenuButton<OrderStatus?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) => setState(() => _filterStatus = status),
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('Todos')),
              const PopupMenuItem(value: OrderStatus.pending, child: Text('Pendientes')),
              const PopupMenuItem(value: OrderStatus.confirmed, child: Text('Confirmados')),
              const PopupMenuItem(value: OrderStatus.delivered, child: Text('Entregados')),
              const PopupMenuItem(value: OrderStatus.cancelled, child: Text('Cancelados')),
            ],
          ),
        ],
      ),
      body: Consumer<OrderController>(
        builder: (context, controller, child) {
          final orders = _filterStatus == null
              ? controller.orders
              : controller.getOrdersByStatus(_filterStatus!);

          if (orders.isEmpty) {
            return EmptyState(
              icon: Icons.delivery_dining,
              title: 'No hay pedidos',
              message: _filterStatus == null
                  ? 'No hay pedidos para entregar'
                  : 'No hay pedidos con este estado',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) => _DeliveryOrderCard(
              order: orders[index],
              onTap: () => _navigateToDetail(context, orders[index].id),
              onGenerateQR: () => _generateSingleQR(context, orders[index]),
              onDelete: () => _deleteOrder(context, orders[index].id),
            ),
          );
        },
      ),
    );
  }

  void _navigateToDetail(BuildContext context, String orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailView(orderId: orderId)),
    );
  }

  void _deleteOrder(BuildContext context, String orderId) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Eliminar pedido?',
      message: 'Esta acción no se puede deshacer',
      confirmText: 'Eliminar',
    );
    
    if (confirm == true && context.mounted) {
      await context.read<OrderController>().deleteOrder(orderId);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Pedido eliminado correctamente');
      }
    }
  }

  void _scanQR(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QRScannerView()),
    );
    
    if (result != null && result is int && context.mounted) {
      MessageHelper.showSuccess(context, 'Se importaron $result pedidos');
    }
  }

  void _generateQR(BuildContext context) {
    final controller = context.read<OrderController>();
    final orders = controller.orders;
    
    if (orders.isEmpty) {
      MessageHelper.showError(context, 'No hay pedidos para generar QR');
      return;
    }
    
    // Mostrar diálogo para seleccionar qué pedidos incluir
    _showGenerateQRDialog(context, orders);
  }

  void _showGenerateQRDialog(BuildContext context, List<Order> allOrders) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Generar QR de Pedidos', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Selecciona qué pedidos incluir en el QR:',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _buildQROptionButton(
              ctx,
              'Todos los Pedidos',
              '${allOrders.length} pedidos',
              Icons.list_alt,
              AppColors.primary,
              () => _generateQRForOrders(ctx, allOrders, 'Todos'),
            ),
            const SizedBox(height: 8),
            _buildQROptionButton(
              ctx,
              'Solo Entregados',
              '${allOrders.where((o) => o.status == OrderStatus.delivered).length} pedidos',
              Icons.check_circle,
              AppColors.success,
              () => _generateQRForOrders(
                ctx,
                allOrders.where((o) => o.status == OrderStatus.delivered).toList(),
                'Entregados',
              ),
            ),
            const SizedBox(height: 8),
            _buildQROptionButton(
              ctx,
              'Pendientes y Confirmados',
              '${allOrders.where((o) => o.status == OrderStatus.pending || o.status == OrderStatus.confirmed).length} pedidos',
              Icons.schedule,
              AppColors.warning,
              () => _generateQRForOrders(
                ctx,
                allOrders.where((o) => o.status == OrderStatus.pending || o.status == OrderStatus.confirmed).toList(),
                'Pendientes',
              ),
            ),
            const SizedBox(height: 8),
            _buildQROptionButton(
              ctx,
              'Solo Cancelados',
              '${allOrders.where((o) => o.status == OrderStatus.cancelled).length} pedidos',
              Icons.cancel,
              AppColors.error,
              () => _generateQRForOrders(
                ctx,
                allOrders.where((o) => o.status == OrderStatus.cancelled).toList(),
                'Cancelados',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildQROptionButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  void _generateQRForOrders(BuildContext dialogContext, List<Order> orders, String type) {
    Navigator.pop(dialogContext);
    
    if (orders.isEmpty) {
      MessageHelper.showError(context, 'No hay pedidos de tipo "$type"');
      return;
    }
    
    _showQRDialog(context, orders, type);
  }

  void _generateSingleQR(BuildContext context, Order order) {
    _showQRDialog(context, [order], 'Pedido Individual');
  }

  void _showQRDialog(BuildContext context, List<Order> orders, String type) {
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
      'o': ordersData,
      't': orders.fold<double>(0, (sum, order) => sum + order.total),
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
                'Reporte de $type',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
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

  void _logout(BuildContext context) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Cambiar de rol?',
      message: 'Volverás a la pantalla de selección de rol',
      confirmText: 'Cambiar',
    );
    if (confirm == true && context.mounted) {
      await context.read<UserController>().logout();
    }
  }
}

class _DeliveryOrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final VoidCallback onGenerateQR;
  final VoidCallback onDelete;

  const _DeliveryOrderCard({
    required this.order,
    required this.onTap,
    required this.onGenerateQR,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Imágenes de fondo de los productos
          Positioned.fill(
            child: _buildProductImagesBackground(),
          ),
          // Overlay oscuro
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.75),
                    Colors.black.withOpacity(0.85),
                  ],
                ),
              ),
            ),
          ),
          // Contenido
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                            Row(
                              children: [
                                Icon(Icons.person, size: 18, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    order.customer.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${order.id}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.qr_code, size: 20),
                            color: AppColors.accent,
                            tooltip: 'Generar QR',
                            onPressed: onGenerateQR,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            color: AppColors.error,
                            tooltip: 'Eliminar',
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(status: order.status, compact: true),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        Formatters.formatDate(order.createdAt),
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  if (order.deliveryTime != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Text(
                          'Entrega: ${Formatters.formatTime(order.deliveryTime!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (order.customer.address != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: AppColors.error),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            order.customer.address!,
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${order.items.length} productos',
                        style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                      ),
                      Text(
                        Formatters.formatCurrency(order.total),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  if (order.status != OrderStatus.delivered && order.status != OrderStatus.cancelled) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _markAsDelivered(context, order.id),
                            icon: const Icon(Icons.check_circle, size: 18),
                            label: const Text('Entregado'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _cancelOrder(context, order.id),
                            icon: const Icon(Icons.cancel, size: 18),
                            label: const Text('Cancelar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImagesBackground() {
    final productImages = order.items
        .where((item) => item.product.imageUrl != null)
        .map((item) => item.product.imageUrl!)
        .toList();

    if (productImages.isEmpty) {
      return Image.asset(
        'assets/4-900x675.jpg',
        fit: BoxFit.cover,
      );
    }

    // Si hay pocas imágenes, mostrarlas en mosaico simple
    if (productImages.length <= 2) {
      return Row(
        children: productImages.map((imagePath) => Expanded(
          child: Image.file(
            File(imagePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(color: AppColors.cardBackground),
          ),
        )).toList(),
      );
    }

    // Si hay más imágenes, crear un mosaico complejo
    return Stack(
      children: [
        // Imagen principal
        Positioned.fill(
          child: Image.file(
            File(productImages[0]),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(color: AppColors.cardBackground),
          ),
        ),
        // Cuadritos adicionales en diferentes posiciones
        ...List.generate(
          productImages.length > 10 ? 10 : productImages.length,
          (index) {
            if (index == 0) return const SizedBox.shrink();
            
            // Posiciones y tamaños variados
            final positions = <Map<String, double?>>[
              {'top': 10.0, 'right': 10.0, 'size': 60.0},
              {'bottom': 10.0, 'right': 10.0, 'size': 50.0},
              {'top': 80.0, 'right': 10.0, 'size': 45.0},
              {'bottom': 70.0, 'right': 10.0, 'size': 55.0},
              {'top': 10.0, 'left': 10.0, 'size': 40.0},
              {'bottom': 10.0, 'left': 10.0, 'size': 50.0},
              {'top': 60.0, 'left': 10.0, 'size': 35.0},
              {'bottom': 70.0, 'left': 70.0, 'size': 45.0},
              {'top': 40.0, 'right': 80.0, 'size': 40.0},
            ];
            
            if (index - 1 >= positions.length) return const SizedBox.shrink();
            
            final pos = positions[index - 1];
            
            return Positioned(
              top: pos['top'],
              bottom: pos['bottom'],
              left: pos['left'],
              right: pos['right'],
              child: Container(
                width: pos['size']!,
                height: pos['size']!,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    File(productImages[index]),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.cardBackground.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _markAsDelivered(BuildContext context, String orderId) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Marcar como entregado?',
      message: 'El pedido será marcado como completado',
      confirmText: 'Confirmar',
    );
    if (confirm == true) {
      await context.read<OrderController>().updateOrderStatus(orderId, OrderStatus.delivered);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Pedido marcado como entregado');
      }
    }
  }

  void _cancelOrder(BuildContext context, String orderId) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Cancelar pedido?',
      message: 'Esta acción marcará el pedido como cancelado',
      confirmText: 'Cancelar Pedido',
    );
    if (confirm == true) {
      await context.read<OrderController>().updateOrderStatus(orderId, OrderStatus.cancelled);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Pedido cancelado');
      }
    }
  }
}

