import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/order.dart';
import '../../models/customer.dart';
import '../../models/order_item.dart';
import '../../models/product.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';

class QRScannerView extends StatefulWidget {
  const QRScannerView({super.key});

  @override
  State<QRScannerView> createState() => _QRScannerViewState();
}

class _QRScannerViewState extends State<QRScannerView> {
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

    print('📱 QR Escaneado por REPARTIDOR');
    print('📱 Código completo: $code');
    
    try {
      // Parsear el JSON del QR
      final data = jsonDecode(code);
      print('📋 Datos parseados correctamente');
      print('📋 Tipo de data: ${data.runtimeType}');
      
      if (data is Map) {
        print('📋 Claves en el QR: ${data.keys.toList()}');
        print('📋 Contiene "o": ${data.containsKey("o")}');
        print('📋 Contiene "pedidos": ${data.containsKey("pedidos")}');
      }
      
      // Soporte para formato nuevo (simplificado) y antiguo
      dynamic pedidosData;
      if (data is Map) {
        pedidosData = data['o'] ?? data['pedidos'];
        print('📋 Extrayendo pedidos de clave: ${data.containsKey("o") ? "o" : "pedidos"}');
      }
      
      print('📋 pedidosData encontrado: ${pedidosData != null ? "Sí" : "No"}');
      print('📋 Tipo de pedidosData: ${pedidosData?.runtimeType}');
      
      if (pedidosData is List) {
        print('📋 Número de pedidos en lista: ${pedidosData.length}');
        if (pedidosData.isNotEmpty) {
          print('📋 Primer pedido: ${pedidosData[0]}');
        }
      }
      
      if (pedidosData == null || pedidosData is! List) {
        print('❌ QR inválido: no contiene datos de pedidos');
        if (mounted) {
          MessageHelper.showError(context, 'QR inválido: no contiene datos de pedidos');
        }
        return;
      }

      print('📦 Se encontraron ${pedidosData.length} pedidos para importar');
      int importedCount = 0;
      int skippedCount = 0;

      // Importar cada pedido
      for (var pedidoData in pedidosData) {
        final cliente = pedidoData['c'] ?? pedidoData['cliente'] ?? 'Cliente Importado';
        print('🔄 Importando pedido: $cliente');
        final wasImported = await _importOrder(pedidoData);
        if (wasImported) {
          importedCount++;
        } else {
          skippedCount++;
        }
      }

      if (mounted) {
        Navigator.pop(context, importedCount);
        if (importedCount > 0) {
          MessageHelper.showSuccess(
            context,
            'Se importaron $importedCount pedidos correctamente',
          );
        } else if (skippedCount > 0) {
          MessageHelper.showInfo(
            context,
            'Todos los pedidos ya existen ($skippedCount omitidos)',
          );
        }
      }
    } catch (e) {
      print('❌ Error al procesar QR: $e');
      if (mounted) {
        MessageHelper.showError(context, 'Error al importar pedidos: $e');
        Navigator.pop(context);
      }
    }
  }

  Future<bool> _importOrder(Map<String, dynamic> pedidoData) async {
    try {
      print('🔍 Procesando pedido: ${pedidoData}');
      
      // Obtener ID del pedido original
      final orderId = pedidoData['id'] ?? 'IMP_${DateTime.now().millisecondsSinceEpoch}';
      
      // Verificar si el pedido ya existe
      final orderController = context.read<OrderController>();
      final existingOrder = orderController.orders.where((o) => o.id == orderId).firstOrNull;
      
      if (existingOrder != null) {
        print('⚠️ Pedido ya existe: $orderId - OMITIENDO');
        return false; // No se importó
      }
      
      // Obtener información del cliente
      final customerName = pedidoData['c'] ?? pedidoData['cliente'] ?? 'Cliente Importado';
      final customerPhone = pedidoData['phone'];
      final customerAddress = pedidoData['address'];
      
      // Crear cliente
      final customer = Customer(
        id: 'CST${DateTime.now().millisecondsSinceEpoch}',
        name: customerName,
        phone: customerPhone,
        address: customerAddress,
      );
      
      print('👤 Cliente: ${customer.name}');
      await context.read<CustomerController>().addCustomer(customer);

      // Crear items del pedido
      final items = <OrderItem>[];
      
      // Formato nuevo con lista de items detallados
      final itemsData = pedidoData['items'];
      
      if (itemsData != null && itemsData is List) {
        print('📦 Procesando ${itemsData.length} productos (formato nuevo)');
        
        for (var itemData in itemsData) {
          final nombre = itemData['name'] ?? 'Producto';
          final cantidad = itemData['qty'] ?? 1;
          final precio = (itemData['price'] ?? 0.0).toDouble();
          
          print('🍽️ Producto: $nombre - Cantidad: $cantidad - Precio: \$${precio}');
          
          // Buscar producto existente o crear uno nuevo
          final existingProducts = context.read<ProductController>().products;
          var product = existingProducts.where(
            (p) => p.name.toLowerCase() == nombre.toLowerCase()
          ).firstOrNull;
          
          if (product == null) {
            // Crear nuevo producto con el precio del QR
            product = Product(
              id: 'PRD${DateTime.now().millisecondsSinceEpoch}_${nombre.hashCode}',
              name: nombre,
              price: precio,
              emoji: '🍽️',
            );
            await context.read<ProductController>().addProduct(product);
            print('✅ Producto creado: ${product.name} con precio \$${precio}');
          } else {
            // Si el producto existe pero el precio es diferente, crear una copia con el precio del QR
            if (product.price != precio) {
              product = Product(
                id: product.id,
                name: product.name,
                price: precio, // ✅ Usar precio del QR
                emoji: product.emoji,
                description: product.description,
                categoryId: product.categoryId,
                imageUrl: product.imageUrl,
              );
              print('⚠️ Producto existe pero con precio diferente. Usando precio del QR: \$${precio}');
            }
          }
          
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
          print('📦 Procesando ${productosList.length} productos (formato antiguo)');
          
          for (var prodStr in productosList) {
            final parts = prodStr.split('x');
            if (parts.length == 2) {
              final nombre = parts[0].trim();
              final cantidad = int.tryParse(parts[1]) ?? 1;
              
              final existingProducts = context.read<ProductController>().products;
              var product = existingProducts.where(
                (p) => p.name.toLowerCase() == nombre.toLowerCase()
              ).firstOrNull;
              
              if (product == null) {
                product = Product(
                  id: 'PRD${DateTime.now().millisecondsSinceEpoch}_${nombre.hashCode}',
                  name: nombre,
                  price: 0.0,
                  emoji: '🍽️',
                );
                await context.read<ProductController>().addProduct(product);
              }
              
              items.add(OrderItem(
                product: product,
                quantity: cantidad,
                discount: 0.0,
              ));
            }
          }
        }
      }

      if (items.isEmpty) {
        print('⚠️ No se pudieron procesar los productos');
        return false; // No se importó
      }

      // Parsear estado
      OrderStatus status = OrderStatus.pending;
      if (pedidoData['s'] != null) {
        try {
          status = OrderStatus.values.firstWhere((e) => e.name == pedidoData['s']);
        } catch (e) {
          status = OrderStatus.pending;
        }
      }

      // Crear el pedido con el ID original
      final order = Order(
        id: orderId,
        customer: customer,
        items: items,
        createdAt: pedidoData['date'] != null 
            ? DateTime.parse(pedidoData['date']) 
            : DateTime.now(),
        status: status,
        notes: 'Importado desde QR',
      );

      final totalFromQR = (pedidoData['t'] ?? 0.0).toDouble();
      final totalCalculated = order.total;
      
      print('💾 Guardando pedido: ${order.id}');
      print('   📊 Total del QR: \$${totalFromQR}');
      print('   🧮 Total calculado: \$${totalCalculated}');
      print('   🍽️ Items: ${items.length}');
      
      // Verificar si los totales coinciden
      if ((totalFromQR - totalCalculated).abs() > 0.01) {
        print('⚠️ ADVERTENCIA: Los totales no coinciden!');
        print('   Items en el pedido:');
        for (var item in items) {
          print('   - ${item.product.name}: \$${item.product.price} x ${item.quantity} = \$${item.total}');
        }
      }
      
      await orderController.saveOrderDirectly(order);
      print('✅ Pedido importado: ${order.id} - Cliente: ${customer.name} - Items: ${items.length} - Total: \$${totalCalculated}');
      return true; // Se importó exitosamente
    } catch (e) {
      print('❌ Error al importar pedido: $e');
      return false; // No se importó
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
                      'Escanear QR de Pedidos',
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
                  Icon(Icons.qr_code_scanner, color: AppColors.accent, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Coloca el código QR dentro del marco',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Se importarán automáticamente los pedidos',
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

