import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../controllers/category_controller.dart';
import '../../models/category.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../widgets/empty_state.dart';
import 'category_form_view.dart';
import 'category_qr_scanner_view.dart';

class CategoryListView extends StatelessWidget {
  const CategoryListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<CategoryController>(
        builder: (context, controller, child) {
          if (controller.categories.isEmpty) {
            return const EmptyState(
              icon: Icons.category,
              title: 'Sin categorías',
              message: 'Crea tu primera categoría para organizar productos',
            );
          }

          return Column(
            children: [
              // Header con botones QR
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  border: Border(
                    bottom: BorderSide(color: AppColors.divider),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestión de Categorías',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _scanQR(context),
                            icon: const Icon(Icons.qr_code_scanner, size: 18),
                            label: const Text('Escanear QR'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        if (controller.categories.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showQRDialog(context, controller.categories),
                              icon: const Icon(Icons.qr_code, size: 18),
                              label: const Text('Generar QR'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: Colors.black87,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Lista de categorías
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) => _CategoryCard(
                    category: controller.categories[index],
                    onTap: () => _navigateToEdit(context, controller.categories[index]),
                    onDelete: () => _deleteCategory(context, controller, controller.categories[index].id),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToCreate(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Categoría'),
      ),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoryFormView()),
    );
  }

  void _navigateToEdit(BuildContext context, Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryFormView(category: category)),
    );
  }

  void _deleteCategory(BuildContext context, CategoryController controller, String categoryId) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Eliminar categoría?',
      message: 'Esta acción no se puede deshacer',
      confirmText: 'Eliminar',
    );
    if (confirm == true) {
      await controller.deleteCategory(categoryId);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Categoría eliminada correctamente');
      }
    }
  }

  void _scanQR(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoryQRScannerView()),
    );
    
    if (result != null && result is int) {
      print('✅ Se importaron $result categorías');
    }
  }

  void _showQRDialog(BuildContext context, List<Category> categories) {
    // Limitar a máximo 10 categorías por QR
    if (categories.length > 10) {
      MessageHelper.showWarning(
        context, 
        'Solo se pueden exportar máximo 10 categorías por QR. Se exportarán las primeras 10.'
      );
      categories = categories.take(10).toList();
    }
    
    // Formato ultra-compacto: nombre|color separado por ;
    // No incluimos descripción para reducir tamaño
    final categoriesData = categories.map((category) {
      return '${category.name}|${category.color}';
    }).join(';');

    final jsonData = jsonEncode({'c': categoriesData});
    print('📱 QR generado con ${categories.length} categorías - Tamaño: ${jsonData.length} chars');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.cardBackground,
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
                      'Código QR de Categorías',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Escanea este código para transferir ${categories.length} categorías',
                style: const TextStyle(color: Colors.white70),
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
                '${categories.length} categorías',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(category.color.replaceFirst('#', '0xFF')));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.category,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (category.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        category.description!,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: AppColors.error),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
