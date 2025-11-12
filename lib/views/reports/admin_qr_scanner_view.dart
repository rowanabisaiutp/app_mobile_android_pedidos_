import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../models/customer.dart';
import '../../models/order_item.dart';
import '../../models/product.dart';
import '../../controllers/order_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../orders/delivery_report_view.dart';

class AdminQRScannerView extends StatefulWidget {
  const AdminQRScannerView({super.key});

  @override
  State<AdminQRScannerView> createState() => _AdminQRScannerViewState();
}

class _AdminQRScannerViewState extends State<AdminQRScannerView> {
  bool _isProcessing = false;
  final MobileScannerController _controller = MobileScannerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    
    final String? code = barcodes.first.rawValue;
    if (code == null) return;

    setState(() => _isProcessing = true);
    _controller.stop();

    print('📱 QR Escaneado por Admin: $code');
    
    try {
      final data = jsonDecode(code);
      print('📋 Datos parseados: $data');
      
      dynamic pedidosData;
      if (data is Map) {
        pedidosData = data['o'] ?? data['pedidos'];
      }
      
      if (pedidosData == null || pedidosData is! List) {
        if (mounted) {
          MessageHelper.showError(context, 'QR inválido: no contiene datos de pedidos');
        }
        return;
      }

      print('📦 Se encontraron ${pedidosData.length} pedidos en el reporte');
      
      // Obtener controlador de pedidos
      final orderController = context.read<OrderController>();
      final existingOrders = orderController.orders;
      
      // Parsear pedidos y actualizar estados
      final List<Order> parsedOrders = [];
      int updated = 0;
      int notFound = 0;
      
      for (var pedidoData in pedidosData) {
        final orderId = pedidoData['id'] ?? '';
        final statusStr = pedidoData['s'] ?? 'pending';
        
        // Buscar el pedido existente por ID
        final existingOrder = existingOrders.where((o) => o.id == orderId).firstOrNull;
        
        if (existingOrder != null) {
          // El pedido existe, actualizar su estado
          OrderStatus newStatus;
          try {
            newStatus = OrderStatus.values.firstWhere((e) => e.name == statusStr);
          } catch (e) {
            newStatus = OrderStatus.pending;
          }
          
          // Actualizar estado en la base de datos
          await orderController.updateOrderStatus(orderId, newStatus);
          
          // Crear una copia del pedido con el nuevo estado para el reporte
          final updatedOrder = existingOrder.copyWith(status: newStatus);
          parsedOrders.add(updatedOrder);
          updated++;
          
          print('✅ Pedido actualizado: $orderId → ${newStatus.name}');
        } else {
          // El pedido no existe, agregarlo a la lista para mostrar en el reporte
          final order = _parseOrderFromQR(pedidoData);
          if (order != null) {
            parsedOrders.add(order);
            notFound++;
            print('⚠️ Pedido no encontrado en el sistema: $orderId');
          }
        }
      }

      if (mounted) {
        print('📊 Resumen: $updated actualizados, $notFound no encontrados');
        
        // Mostrar vista de resumen con los pedidos actualizados
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DeliveryReportView(
              orders: parsedOrders,
              reportType: 'Reporte del Repartidor',
              updatedCount: updated,
              notFoundCount: notFound,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ Error al procesar QR: $e');
      if (mounted) {
        MessageHelper.showError(context, 'Error al leer el reporte: $e');
        Navigator.pop(context);
      }
    }
  }

  Order? _parseOrderFromQR(Map<String, dynamic> pedidoData) {
    try {
      final customerName = pedidoData['c'] ?? pedidoData['cliente'] ?? 'Cliente';
      final customerPhone = pedidoData['phone'];
      final customerAddress = pedidoData['address'];
      final orderId = pedidoData['id'] ?? 'ORD_${DateTime.now().millisecondsSinceEpoch}';
      final statusStr = pedidoData['s'] ?? 'pending';
      
      // Parsear estado
      OrderStatus status;
      try {
        status = OrderStatus.values.firstWhere((e) => e.name == statusStr);
      } catch (e) {
        status = OrderStatus.pending;
      }

      final customer = Customer(
        id: 'CST${DateTime.now().millisecondsSinceEpoch}',
        name: customerName,
        phone: customerPhone,
        address: customerAddress,
      );

      final items = <OrderItem>[];
      
      // Formato nuevo con items detallados
      final itemsData = pedidoData['items'];
      
      if (itemsData != null && itemsData is List) {
        for (var itemData in itemsData) {
          final nombre = itemData['name'] ?? 'Producto';
          final cantidad = itemData['qty'] ?? 1;
          final precio = (itemData['price'] ?? 0.0).toDouble();
          
          final product = Product(
            id: 'PRD${DateTime.now().millisecondsSinceEpoch}_${nombre.hashCode}',
            name: nombre,
            price: precio,
            emoji: '🍽️',
          );
          
          items.add(OrderItem(
            product: product,
            quantity: cantidad,
            discount: 0.0,
          ));
        }
      } else {
        // Formato antiguo (retrocompatibilidad)
        final productosData = pedidoData['p'] ?? pedidoData['productos'];
        
        if (productosData is String) {
          final productosList = productosData.split(',');
          for (var prodStr in productosList) {
            final parts = prodStr.split('x');
            if (parts.length == 2) {
              final nombre = parts[0].trim();
              final cantidad = int.tryParse(parts[1]) ?? 1;
              
              final product = Product(
                id: 'PRD${DateTime.now().millisecondsSinceEpoch}_${nombre.hashCode}',
                name: nombre,
                price: 0.0,
                emoji: '🍽️',
              );
              
              items.add(OrderItem(
                product: product,
                quantity: cantidad,
                discount: 0.0,
              ));
            }
          }
        }
      }

      return Order(
        id: orderId,
        customer: customer,
        items: items,
        createdAt: pedidoData['date'] != null 
            ? DateTime.parse(pedidoData['date']) 
            : DateTime.now(),
        status: status,
        notes: 'Reporte del repartidor',
      );
    } catch (e) {
      print('❌ Error al parsear pedido: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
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
                  const Expanded(
                    child: Text(
                      'Escanear Reporte de Entregas',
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
          ),
          // Overlay con marco
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Instrucciones
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.assignment_turned_in, color: AppColors.accent, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Escanea el QR del repartidor',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Verás un resumen de entregas con estados',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

