import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/order.dart';
import '../../models/product.dart';
import '../../utils/formatters.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../widgets/status_badge.dart';

class OrderDetailView extends StatefulWidget {
  final String orderId;
  const OrderDetailView({super.key, required this.orderId});

  @override
  State<OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<OrderDetailView> {

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderController>().getOrderById(widget.orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Pedido no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido ${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<OrderStatus>(
            icon: const Icon(Icons.more_vert),
            onSelected: (status) => _updateStatus(context, order.id, status),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: OrderStatus.pending,
                child: Row(
                  children: [
                    Icon(Icons.schedule, color: AppColors.statusPending),
                    SizedBox(width: 8),
                    Text('Pendiente'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: OrderStatus.confirmed,
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: AppColors.statusConfirmed),
                    SizedBox(width: 8),
                    Text('Confirmado'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: OrderStatus.delivered,
                child: Row(
                  children: [
                    Icon(Icons.done_all, color: AppColors.statusDelivered),
                    SizedBox(width: 8),
                    Text('Entregado'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: OrderStatus.cancelled,
                child: Row(
                  children: [
                    Icon(Icons.cancel, color: AppColors.statusCancelled),
                    SizedBox(width: 8),
                    Text('Cancelado'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Información del Cliente',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(icon: Icons.person_outline, label: 'Nombre', value: order.customer.name),
                  if (order.customer.phone != null)
                    _InfoRow(icon: Icons.phone_outlined, label: 'Teléfono', value: order.customer.phone!),
                  if (order.customer.email != null)
                    _InfoRow(icon: Icons.email_outlined, label: 'Email', value: order.customer.email!),
                  if (order.customer.address != null)
                    _InfoRow(icon: Icons.location_on_outlined, label: 'Dirección', value: order.customer.address!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Detalles del Pedido',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(icon: Icons.tag, label: 'ID', value: order.id),
                  _InfoRow(icon: Icons.calendar_today, label: 'Fecha de Creación', value: Formatters.formatDate(order.createdAt)),
                  if (order.deliveryTime != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accent, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, color: AppColors.accent, size: 24),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hora de Entrega',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Formatters.formatTime(order.deliveryTime!),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                      'Estado: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                      StatusBadge(status: order.status),
                    ],
                  ),
                  if (order.notes != null) ...[
                    const Divider(height: 24),
                    _InfoRow(icon: Icons.note, label: 'Notas', value: order.notes!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shopping_basket, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Productos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: AppColors.accent),
                        onPressed: () => _addProduct(context, order),
                        tooltip: 'Agregar Producto',
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  ...order.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'x${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${Formatters.formatCurrency(item.product.price)} c/u',
                                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Formatters.formatCurrency(item.total),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              onPressed: () => _removeProduct(context, order, item.product),
                              tooltip: 'Eliminar',
                            ),
                          ],
                        ),
                      )),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        Formatters.formatCurrency(order.total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updateStatus(BuildContext context, String orderId, OrderStatus status) {
    context.read<OrderController>().updateOrderStatus(orderId, status);
    MessageHelper.showSuccess(context, 'Estado actualizado correctamente');
  }

  void _removeProduct(BuildContext context, Order order, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Confirmar eliminación', style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Eliminar ${product.name} del pedido?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<OrderController>().removeProductFromOrder(order.id, product.id);
      if (mounted) {
        MessageHelper.showSuccess(context, 'Producto eliminado');
      }
    }
  }

  void _addProduct(BuildContext context, Order order) async {
    final products = context.read<ProductController>().products;
    
    if (products.isEmpty) {
      MessageHelper.showWarning(context, 'No hay productos disponibles');
      return;
    }

    Product? selectedProduct;
    int quantity = 1;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text('Agregar Producto', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                value: selectedProduct,
                dropdownColor: AppColors.cardBackground,
                decoration: InputDecoration(
                  labelText: 'Producto',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                items: products.map((product) {
                  return DropdownMenuItem(
                    value: product,
                    child: Text(
                      '${product.name} - ${Formatters.formatCurrency(product.price)}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedProduct = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: quantity.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Cantidad',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  final qty = int.tryParse(value);
                  if (qty != null && qty > 0) {
                    quantity = qty;
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedProduct != null) {
                  Navigator.pop(context, {'product': selectedProduct, 'quantity': quantity});
                } else {
                  MessageHelper.showError(context, 'Selecciona un producto');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      final product = result['product'] as Product;
      final qty = result['quantity'] as int;
      
      await context.read<OrderController>().addProductToOrder(order.id, product, qty);
      if (mounted) {
        MessageHelper.showSuccess(context, 'Producto agregado');
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }
}
