import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../models/product.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/message_helper.dart';
import '../../utils/image_helper.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state.dart';
import 'product_form_view.dart';
import 'product_qr_scanner_view.dart';

class ProductListView extends StatefulWidget {
  const ProductListView({super.key});

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: AppColors.cardBackground,
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gestión de Productos',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                // Botones de QR
                Consumer<ProductController>(
                  builder: (context, controller, child) {
                    return Row(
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
                        if (controller.products.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showQRDialog(context, controller.products),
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
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Buscar productos...',
                    prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: AppColors.textSecondary),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ],
            ),
          ),
          Expanded(child: _buildProductList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }

  Widget _buildProductList() {
    return Consumer<ProductController>(
      builder: (context, controller, child) {
        var products = _searchQuery.isEmpty
            ? controller.products
            : controller.searchProducts(_searchQuery);

        if (products.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2,
            title: 'No hay productos',
            message: _searchQuery.isEmpty
                ? 'Comienza agregando productos'
                : 'No se encontraron productos',
          );
        }

        return GridView.builder(
          padding: Responsive.padding(context, all: 16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: Responsive.spacing(context, 12),
            mainAxisSpacing: Responsive.spacing(context, 12),
            childAspectRatio: Responsive.width(context) < 360 ? 0.75 : 0.85,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) => _ProductCard(
            product: products[index],
            onEdit: () => _navigateToForm(context, products[index]),
            onDelete: () => _deleteProduct(context, controller, products[index].id),
          ),
        );
      },
    );
  }

  void _navigateToForm(BuildContext context, Product? product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductFormView(product: product)),
    );
  }

  void _scanQR(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductQRScannerView()),
    );
    
    if (result != null && result is int) {
      print('✅ Se importaron $result productos');
    }
  }

  void _showQRDialog(BuildContext context, List<Product> products) {
    // Limitar a máximo 10 productos por QR para evitar QR muy densos
    if (products.length > 10) {
      MessageHelper.showWarning(
        context, 
        'Solo se pueden exportar máximo 10 productos por QR. Se exportarán los primeros 10.'
      );
      products = products.take(10).toList();
    }
    
    final categoryController = context.read<CategoryController>();
    
    // Formato ultra-compacto usando solo iniciales
    // e|n|p|c (emoji, nombre abreviado, precio, cat)
    final productsData = products.map((product) {
      print('📦 Generando QR para: ${product.name} - Precio: \$${product.price}');
      final catName = categoryController.getCategoryById(product.categoryId)?.name ?? 'G';
      // Abreviar nombre a máximo 15 caracteres
      final shortName = product.name.length > 15 ? product.name.substring(0, 15) : product.name;
      return '${product.emoji}|$shortName|${product.price.toInt()}|$catName';
    }).join(';');

    final jsonData = jsonEncode({'p': productsData});
    print('📱 QR generado con ${products.length} productos - Tamaño: ${jsonData.length} chars');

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
                      'Código QR de Productos',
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
                'Escanea este código para transferir ${products.length} productos',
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
                '${products.length} productos',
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

  void _deleteProduct(BuildContext context, ProductController controller, String id) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Eliminar producto?',
      message: 'Esta acción no se puede deshacer',
      confirmText: 'Eliminar',
    );
    if (confirm == true) {
      // Obtener el producto antes de eliminarlo para borrar su imagen
      final product = controller.getProductById(id);
      if (product?.imageUrl != null) {
        await ImageHelper.deleteImage(product!.imageUrl);
      }
      
      await controller.deleteProduct(id);
      if (context.mounted) {
        MessageHelper.showSuccess(context, 'Producto eliminado');
      }
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          image: product.imageUrl != null
              ? DecorationImage(
                  image: FileImage(File(product.imageUrl!)),
                  fit: BoxFit.cover,
                  onError: (error, stackTrace) {},
                )
              : null,
          color: product.imageUrl == null ? AppColors.cardBackground : null,
        ),
        child: Stack(
          children: [
            // Gradiente oscuro para legibilidad
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            // Contenido
            Padding(
              padding: Responsive.padding(context, all: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header con botones y precio
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Menú de opciones
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert, color: Colors.white, size: Responsive.iconSize(context, 20)),
                        padding: EdgeInsets.zero,
                        color: AppColors.cardBackground,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, color: AppColors.primary, size: 18),
                                SizedBox(width: 12),
                                Text('Editar', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: AppColors.error, size: 18),
                                SizedBox(width: 12),
                                Text('Eliminar', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      // Precio a la derecha
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          Formatters.formatCurrency(product.price),
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 14),
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Info con emoji si no hay imagen
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (product.imageUrl == null) ...[
                        Center(
                          child: Text(product.emoji, style: TextStyle(fontSize: Responsive.fontSize(context, 32))),
                        ),
                        SizedBox(height: Responsive.spacing(context, 8)),
                      ],
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 18),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (product.description != null) ...[
                        SizedBox(height: Responsive.spacing(context, 2)),
                        Text(
                          product.description!,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 10),
                            color: Colors.white,
                            shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Consumer<CategoryController>(
                        builder: (context, categoryController, child) {
                          final category = categoryController.getCategoryById(product.categoryId);
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.accent.withOpacity(0.6)),
                            ),
                            child: Text(
                              category?.name ?? 'General',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

