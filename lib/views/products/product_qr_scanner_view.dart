import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../utils/id_generator.dart';

class ProductQRScannerView extends StatefulWidget {
  const ProductQRScannerView({super.key});

  @override
  State<ProductQRScannerView> createState() => _ProductQRScannerViewState();
}

class _ProductQRScannerViewState extends State<ProductQRScannerView> {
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

    print('📱 QR Escaneado: $code');
    
    try {
      final data = jsonDecode(code);
      print('📋 Datos parseados: $data');
      
      if (data is! Map || data['p'] == null) {
        print('❌ QR inválido: no contiene datos de productos');
        if (mounted) {
          MessageHelper.showError(context, 'QR inválido: no contiene datos de productos');
        }
        return;
      }

      final productsDataRaw = data['p'];
      List<dynamic> productsList = [];
      
      // Verificar si es string compacto o lista
      if (productsDataRaw is String) {
        // Formato nuevo: "emoji|nombre|precio|cat;emoji|nombre|precio|cat"
        productsList = productsDataRaw.split(';');
      } else if (productsDataRaw is List) {
        // Formato antiguo o nuevo de lista
        productsList = productsDataRaw;
      }
      
      print('📦 Se encontraron ${productsList.length} productos para importar');
      int importedCount = 0;
      int skippedCount = 0;

      for (var productData in productsList) {
        print('🔄 Importando producto: $productData');
        final result = await _importProduct(productData);
        if (result == true) {
          importedCount++;
        } else {
          skippedCount++;
        }
      }

      if (mounted) {
        Navigator.pop(context, importedCount);
        if (skippedCount > 0) {
          MessageHelper.showSuccess(
            context,
            'Se importaron $importedCount productos. $skippedCount ya existían.',
          );
        } else {
          MessageHelper.showSuccess(
            context,
            'Se importaron $importedCount productos correctamente',
          );
        }
      }
    } catch (e) {
      print('❌ Error al procesar QR: $e');
      if (mounted) {
        MessageHelper.showError(context, 'Error al importar productos: $e');
        Navigator.pop(context);
      }
    }
  }

  Future<bool> _importProduct(dynamic productData) async {
    try {
      print('🔍 Procesando producto: ${productData}');
      
      String emoji = '🍽️';
      String name = 'Producto Importado';
      double price = 0.0;
      String categoryName = 'General';
      
      // Nuevo formato: string separado por |
      if (productData is String) {
        final parts = productData.split('|');
        if (parts.length >= 4) {
          emoji = parts[0];
          name = parts[1];
          price = double.tryParse(parts[2]) ?? 0.0;
          categoryName = parts[3];
        }
      } 
      // Formato antiguo: objeto JSON
      else if (productData is Map) {
        emoji = productData['e'] ?? '🍽️';
        name = productData['n'] ?? 'Producto Importado';
        categoryName = productData['cn'] ?? 'General';
        
        if (productData['p'] != null) {
          if (productData['p'] is int) {
            price = (productData['p'] as int).toDouble();
          } else if (productData['p'] is double) {
            price = productData['p'];
          } else {
            price = double.tryParse(productData['p'].toString()) ?? 0.0;
          }
        }
      }
      
      // Verificar si el producto ya existe
      final productController = context.read<ProductController>();
      final existingProduct = productController.products.firstWhere(
        (p) => p.name.toLowerCase() == name.toLowerCase(),
        orElse: () => Product(
          id: '',
          name: '',
          price: 0,
          emoji: '',
          categoryId: '',
        ),
      );
      
      if (existingProduct.id.isNotEmpty) {
        print('⚠️ Producto "${name}" ya existe, omitiendo...');
        return false;
      }
      
      // Buscar o crear categoría
      final categoryController = context.read<CategoryController>();
      final existingCategory = categoryController.categories.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
        orElse: () => Category(
          id: IdGenerator.generateCategoryId(),
          name: categoryName,
          color: '#FF5722',
          createdAt: DateTime.now(),
        ),
      );
      
      // Si la categoría no existe, crearla
      if (!categoryController.categories.contains(existingCategory)) {
        await categoryController.addCategory(existingCategory);
      }
      
      final product = Product(
        id: IdGenerator.generateProductId(),
        name: name,
        price: price,
        emoji: emoji,
        categoryId: existingCategory.id,
      );
      
      print('💾 Guardando producto: ${product.id} - ${product.name} - Precio: \$${price}');
      await productController.addProduct(product);
      print('✅ Producto importado: ${product.id} - ${product.name} - Precio: \$${price}');
      return true;
    } catch (e) {
      print('❌ Error al importar producto: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escanear QR de Productos'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Overlay con guía
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Instrucciones
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_scanner, color: AppColors.accent, size: 48),
                  SizedBox(height: 12),
                  Text(
                    'Coloca el código QR dentro del recuadro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Se importarán los productos automáticamente',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.accent),
                    SizedBox(height: 16),
                    Text(
                      'Procesando...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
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

