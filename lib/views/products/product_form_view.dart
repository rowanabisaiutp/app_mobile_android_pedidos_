import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../models/product.dart';
import '../../models/category.dart' as models;
import '../../utils/app_theme.dart';
import '../../utils/validators.dart';
import '../../utils/id_generator.dart';
import '../../utils/message_helper.dart';
import '../../utils/image_helper.dart';
import '../../widgets/custom_text_field.dart';

class ProductFormView extends StatefulWidget {
  final Product? product;
  const ProductFormView({super.key, this.product});

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  models.Category? _selectedCategory;
  String _selectedEmoji = '🍔';
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  final List<String> _emojis = ['🍕', '🍔', '🌭', '🌮', '🍟', '🧅', '🍗', '🥤', '💧', '🧃', '🍦', '🍰', '🥧'];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _descriptionController.text = widget.product!.description ?? '';
      if (widget.product!.categoryId != null) {
        final categories = context.read<CategoryController>().categories;
        try {
          _selectedCategory = categories.firstWhere(
            (cat) => cat.id == widget.product!.categoryId,
          );
        } catch (e) {
          _selectedCategory = null;
        }
      }
      _selectedEmoji = widget.product!.emoji;
      _imagePath = widget.product!.imageUrl;
    }
  }

  Future<void> _pickImage() async {
    print('🖼️ Iniciando selección de imagen...');
    try {
      print('📱 Abriendo galería...');
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      print('📸 Imagen seleccionada: ${image?.path ?? "ninguna"}');
      
      if (image != null) {
        print('✅ Estableciendo ruta de imagen: ${image.path}');
        setState(() => _imagePath = image.path);
        print('✅ Imagen guardada exitosamente');
      } else {
        print('⚠️ No se seleccionó ninguna imagen');
      }
    } catch (e, stackTrace) {
      print('❌ ERROR al seleccionar imagen: $e');
      print('📋 StackTrace: $stackTrace');
      if (mounted) {
        MessageHelper.showError(context, 'Error al seleccionar imagen: $e');
      }
    }
  }

  Widget _buildCategorySelector() {
    return Consumer<CategoryController>(
      builder: (context, categoryController, child) {
        if (categoryController.categories.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                Icon(Icons.category, color: AppColors.textSecondary, size: 32),
                const SizedBox(height: 8),
                Text(
                  'No hay categorías disponibles',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Crea categorías primero en la pestaña "Categorías"',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Categoría',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _showCategorySelector(categoryController.categories),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    Icon(Icons.category, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _selectedCategory != null
                          ? Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Color(int.parse(_selectedCategory!.color.replaceFirst('#', '0xFF'))),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedCategory!.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'Seleccionar categoría',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCategorySelector(List<models.Category> categories) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Seleccionar Categoría',
          style: TextStyle(color: Colors.white),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length + 1, // +1 para "Sin categoría"
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(
                  leading: Icon(Icons.clear, color: AppColors.textSecondary),
                  title: Text(
                    'Sin categoría',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    setState(() => _selectedCategory = null);
                    Navigator.pop(context);
                  },
                );
              }

              final category = categories[index - 1];
              final categoryColor = Color(int.parse(category.color.replaceFirst('#', '0xFF')));
              final isSelected = _selectedCategory?.id == category.id;

              return ListTile(
                leading: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.category,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: category.description != null
                    ? Text(
                        category.description!,
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    : null,
                trailing: isSelected
                    ? Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedCategory = category);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      // Mostrar loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );

      // Guardar imagen permanentemente si hay una nueva
      String? permanentImagePath = _imagePath;
      if (_imagePath != null && _imagePath != widget.product?.imageUrl) {
        print('🔄 Copiando imagen al almacenamiento interno...');
        permanentImagePath = await ImageHelper.saveImagePermanently(_imagePath!);
        if (permanentImagePath == null) {
          if (mounted) {
            Navigator.pop(context); // Cerrar loading
            MessageHelper.showError(context, 'Error al guardar la imagen');
          }
          return;
        }
      }

      final product = Product(
        id: widget.product?.id ?? IdGenerator.generateProductId(),
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        description: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text.trim() : null,
        categoryId: _selectedCategory?.id,
        emoji: _selectedEmoji,
        imageUrl: permanentImagePath,
      );

      final controller = context.read<ProductController>();
      
      // Si es actualización y cambió la imagen, eliminar la anterior
      if (widget.product != null && 
          widget.product!.imageUrl != null && 
          widget.product!.imageUrl != permanentImagePath) {
        await ImageHelper.deleteImage(widget.product!.imageUrl);
      }

      if (widget.product == null) {
        await controller.addProduct(product);
        if (mounted) {
          Navigator.pop(context); // Cerrar loading
          MessageHelper.showSuccess(context, 'Producto agregado');
        }
      } else {
        await controller.updateProduct(widget.product!.id, product);
        if (mounted) {
          Navigator.pop(context); // Cerrar loading
          MessageHelper.showSuccess(context, 'Producto actualizado');
        }
      }
      
      if (mounted) Navigator.pop(context);
    }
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
                Text(
                  widget.product == null ? 'Nuevo Producto' : 'Editar Producto',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Imagen del producto:', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: _imagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(_imagePath!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate, size: 64, color: AppColors.textSecondary),
                                const SizedBox(height: 8),
                                Text(
                                  'Toca para agregar imagen',
                                  style: TextStyle(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Selecciona un emoji:', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _emojis.map((emoji) => GestureDetector(
                      onTap: () => setState(() => _selectedEmoji = emoji),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedEmoji == emoji ? AppColors.primary : AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedEmoji == emoji ? AppColors.primary : AppColors.divider,
                            width: 2,
                          ),
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 32)),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameController,
                    label: 'Nombre *',
                    icon: Icons.restaurant,
                    validator: (v) => Validators.validateRequired(v, 'Nombre'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _priceController,
                    label: 'Precio *',
                    icon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                    validator: Validators.validatePrice,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Descripción',
                    icon: Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildCategorySelector(),
                ],
              ),
            ),
          ),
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
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save, color: Colors.white),
              label: Text(
                widget.product == null ? 'Agregar Producto' : 'Guardar Cambios',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

