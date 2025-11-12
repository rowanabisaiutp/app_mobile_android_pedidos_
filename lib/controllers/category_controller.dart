import 'package:flutter/foundation.dart';
import '../models/category.dart' as models;
import '../database/database_helper.dart';
import '../utils/id_generator.dart';

class CategoryController extends ChangeNotifier {
  List<models.Category> _categories = [];
  final _db = DatabaseHelper.instance;

  List<models.Category> get categories => List.unmodifiable(_categories);

  CategoryController() {
    loadCategories();
  }

  Future<void> loadCategories() async {
    _categories = await _db.getAllCategories();
    notifyListeners();
  }

  Future<void> addCategory(models.Category category) async {
    await _db.insertCategory(category);
    await loadCategories();
  }

  Future<void> updateCategory(String id, models.Category category) async {
    await _db.updateCategory(category);
    await loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    await loadCategories();
  }

  models.Category? getCategoryById(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // Método para crear una categoría con ID automático
  models.Category createCategory({
    required String name,
    required String color,
    String? description,
  }) {
    return models.Category(
      id: IdGenerator.generateCategoryId(),
      name: name,
      color: color,
      description: description,
      createdAt: DateTime.now(),
    );
  }
}
