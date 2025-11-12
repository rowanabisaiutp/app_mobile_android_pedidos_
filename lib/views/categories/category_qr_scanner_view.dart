import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../controllers/category_controller.dart';
import '../../models/category.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../utils/id_generator.dart';

class CategoryQRScannerView extends StatefulWidget {
  const CategoryQRScannerView({super.key});

  @override
  State<CategoryQRScannerView> createState() => _CategoryQRScannerViewState();
}

class _CategoryQRScannerViewState extends State<CategoryQRScannerView> {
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
      
      if (data is! Map || data['c'] == null) {
        print('❌ QR inválido: no contiene datos de categorías');
        if (mounted) {
          MessageHelper.showError(context, 'QR inválido: no contiene datos de categorías');
        }
        return;
      }

      final categoriesDataRaw = data['c'];
      List<dynamic> categoriesList = [];
      
      // Verificar si es string compacto o lista
      if (categoriesDataRaw is String) {
        // Formato nuevo: "nombre|color;nombre|color"
        categoriesList = categoriesDataRaw.split(';');
      } else if (categoriesDataRaw is List) {
        // Formato antiguo
        categoriesList = categoriesDataRaw;
      }
      
      print('📦 Se encontraron ${categoriesList.length} categorías para importar');
      int importedCount = 0;
      int skippedCount = 0;

      for (var catData in categoriesList) {
        print('🔄 Importando categoría: $catData');
        final result = await _importCategory(catData);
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
            'Se importaron $importedCount categorías. $skippedCount ya existían.',
          );
        } else {
          MessageHelper.showSuccess(
            context,
            'Se importaron $importedCount categorías correctamente',
          );
        }
      }
    } catch (e) {
      print('❌ Error al procesar QR: $e');
      if (mounted) {
        MessageHelper.showError(context, 'Error al importar categorías: $e');
        Navigator.pop(context);
      }
    }
  }

  Future<bool> _importCategory(dynamic catData) async {
    try {
      print('🔍 Procesando categoría: ${catData}');
      
      String name = 'Categoría Importada';
      String color = '#FF5722';
      
      // Nuevo formato: string "nombre|color"
      if (catData is String) {
        final parts = catData.split('|');
        if (parts.length >= 2) {
          name = parts[0];
          color = parts[1];
        }
      } 
      // Formato antiguo: objeto JSON
      else if (catData is Map) {
        name = catData['n'] ?? 'Categoría Importada';
        color = catData['c'] ?? '#FF5722';
      }
      
      // Verificar si ya existe una categoría con el mismo nombre
      final categoryController = context.read<CategoryController>();
      final existingCategory = categoryController.categories.firstWhere(
        (cat) => cat.name.toLowerCase() == name.toLowerCase(),
        orElse: () => Category(
          id: '',
          name: '',
          color: '',
          createdAt: DateTime.now(),
        ),
      );
      
      if (existingCategory.id.isNotEmpty) {
        print('⚠️ Categoría "${name}" ya existe, omitiendo...');
        return false;
      }
      
      final category = Category(
        id: IdGenerator.generateCategoryId(),
        name: name,
        color: color,
        description: null,
        createdAt: DateTime.now(),
      );
      
      print('💾 Guardando categoría: ${category.id} - ${category.name}');
      await categoryController.addCategory(category);
      print('✅ Categoría importada: ${category.id} - ${category.name}');
      return true;
    } catch (e) {
      print('❌ Error al importar categoría: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escanear QR de Categorías'),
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
                    'Se importarán las categorías automáticamente',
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

