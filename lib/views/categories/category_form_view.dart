import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/category_controller.dart';
import '../../models/category.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_text_field.dart';

class CategoryFormView extends StatefulWidget {
  final Category? category;

  const CategoryFormView({super.key, this.category});

  @override
  State<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<CategoryFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colorController = TextEditingController();
  
  Color _selectedColor = const Color(0xFFDC143C);
  bool _isLoading = false;

  final List<Color> _predefinedColors = [
    const Color(0xFFDC143C), // Rojo
    const Color(0xFF4CAF50), // Verde
    const Color(0xFF2196F3), // Azul
    const Color(0xFFFF9800), // Naranja
    const Color(0xFF9C27B0), // Púrpura
    const Color(0xFF00BCD4), // Cyan
    const Color(0xFFFFC107), // Amarillo
    const Color(0xFF795548), // Marrón
    const Color(0xFF607D8B), // Azul gris
    const Color(0xFFE91E63), // Rosa
    const Color(0xFF3F51B5), // Índigo
    const Color(0xFF8BC34A), // Verde claro
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _descriptionController.text = widget.category!.description ?? '';
      _colorController.text = widget.category!.color;
      _selectedColor = Color(int.parse(widget.category!.color.replaceFirst('#', '0xFF')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == null ? 'Nueva Categoría' : 'Editar Categoría',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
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
                        Icon(Icons.category, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Información de la Categoría',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nombre *',
                      icon: Icons.label,
                      validator: (v) => Validators.validateRequired(v, 'Nombre'),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _descriptionController,
                      label: 'Descripción',
                      icon: Icons.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Color de la Categoría *',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildColorSelector(),
                    const SizedBox(height: 16),
                    _buildColorPreview(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveCategory,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.category == null ? 'Crear Categoría' : 'Actualizar Categoría',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSelector() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _predefinedColors.length,
      itemBuilder: (context, index) {
        final color = _predefinedColors[index];
        final isSelected = _selectedColor == color;

        return GestureDetector(
          onTap: () => _selectColor(color),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 20,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildColorPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _selectedColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _selectedColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _selectedColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.category,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nameController.text.isEmpty ? 'Nombre de la categoría' : _nameController.text,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _descriptionController.text.isEmpty 
                      ? 'Descripción de la categoría' 
                      : _descriptionController.text,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
      _colorController.text = '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
    });
  }

  void _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final category = context.read<CategoryController>().createCategory(
          name: _nameController.text.trim(),
          color: '#${_selectedColor.value.toRadixString(16).substring(2).toUpperCase()}',
          description: _descriptionController.text.trim().isEmpty 
              ? null 
              : _descriptionController.text.trim(),
        );

        if (widget.category == null) {
          await context.read<CategoryController>().addCategory(category);
          if (mounted) {
            MessageHelper.showSuccess(context, 'Categoría creada correctamente');
            Navigator.pop(context);
          }
        } else {
          final updatedCategory = category.copyWith(id: widget.category!.id);
          await context.read<CategoryController>().updateCategory(widget.category!.id, updatedCategory);
          if (mounted) {
            MessageHelper.showSuccess(context, 'Categoría actualizada correctamente');
            Navigator.pop(context);
          }
        }
      } catch (e) {
        if (mounted) {
          MessageHelper.showError(context, 'Error al guardar categoría: $e');
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }
}
