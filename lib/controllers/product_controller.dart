import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../database/database_helper.dart';

class ProductController extends ChangeNotifier {
  List<Product> _products = [];
  final _db = DatabaseHelper.instance;

  List<Product> get products => List.unmodifiable(_products);

  ProductController() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    _products = await _db.getAllProducts();
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    await _db.insertProduct(product);
    await loadProducts();
  }

  Future<void> updateProduct(String id, Product product) async {
    await _db.updateProduct(product);
    await loadProducts();
  }

  Future<void> deleteProduct(String id) async {
    await _db.deleteProduct(id);
    await loadProducts();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Product> searchProducts(String query) =>
      _products.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();

  List<String> getCategories() =>
      _products.map((p) => p.categoryId).where((c) => c != null).toSet().cast<String>().toList();
}

