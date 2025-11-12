import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/customer.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../utils/id_generator.dart';
import '../database/database_helper.dart';

class OrderController extends ChangeNotifier {
  List<Order> _orders = [];
  Order? _currentOrder;
  final _db = DatabaseHelper.instance;

  List<Order> get orders => List.unmodifiable(_orders);
  Order? get currentOrder => _currentOrder;

  OrderController() {
    loadOrders();
  }

  Future<void> loadOrders() async {
    _orders = await _db.getAllOrders();
    notifyListeners();
  }

  List<Order> getOrdersByStatus(OrderStatus status) =>
      _orders.where((order) => order.status == status).toList();

  void createOrder(Customer customer, {String? notes, DateTime? deliveryTime}) {
    _currentOrder = Order(
      id: IdGenerator.generateOrderId(),
      customer: customer,
      items: [],
      createdAt: DateTime.now(),
      notes: notes,
      deliveryTime: deliveryTime,
    );
    notifyListeners();
  }

  void addItem(OrderItem item) {
    if (_currentOrder == null) return;
    final items = List<OrderItem>.from(_currentOrder!.items)..add(item);
    _currentOrder = _currentOrder!.copyWith(items: items);
    notifyListeners();
  }

  void updateItem(int index, OrderItem item) {
    if (_currentOrder == null || index >= _currentOrder!.items.length) return;
    final items = List<OrderItem>.from(_currentOrder!.items);
    items[index] = item;
    _currentOrder = _currentOrder!.copyWith(items: items);
    notifyListeners();
  }

  void removeItem(int index) {
    if (_currentOrder == null || index >= _currentOrder!.items.length) return;
    final items = List<OrderItem>.from(_currentOrder!.items)..removeAt(index);
    _currentOrder = _currentOrder!.copyWith(items: items);
    notifyListeners();
  }

  void updateOrderNotes(String notes) {
    if (_currentOrder == null) return;
    _currentOrder = _currentOrder!.copyWith(notes: notes);
    notifyListeners();
  }

  Future<bool> saveOrder() async {
    if (_currentOrder == null || _currentOrder!.items.isEmpty) return false;
    await _db.insertOrder(_currentOrder!);
    _currentOrder = null;
    await loadOrders();
    return true;
  }

  // Método para guardar un pedido directamente (usado en importación)
  Future<void> saveOrderDirectly(Order order) async {
    await _db.insertOrder(order);
    await loadOrders();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _db.updateOrderStatus(orderId, status);
    await loadOrders();
  }

  void cancelCurrentOrder() {
    _currentOrder = null;
    notifyListeners();
  }

  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteOrder(String id) async {
    await _db.deleteOrder(id);
    await loadOrders();
  }

  Future<void> clearAllOrders() async {
    await _db.deleteAllOrders();
    _orders = [];
    _currentOrder = null;
    notifyListeners();
  }

  Future<void> addProductToOrder(String orderId, Product product, int quantity) async {
    final order = getOrderById(orderId);
    if (order == null) return;

    // Verificar si el producto ya existe en el pedido
    final existingItemIndex = order.items.indexWhere((item) => item.product.id == product.id);
    
    List<OrderItem> updatedItems = List.from(order.items);
    
    if (existingItemIndex != -1) {
      // Si existe, actualizar la cantidad
      final existingItem = updatedItems[existingItemIndex];
      updatedItems[existingItemIndex] = OrderItem(
        product: existingItem.product,
        quantity: existingItem.quantity + quantity,
      );
    } else {
      // Si no existe, agregar nuevo item
      updatedItems.add(OrderItem(
        product: product,
        quantity: quantity,
      ));
    }

    final updatedOrder = order.copyWith(items: updatedItems);
    await _db.updateOrder(updatedOrder);
    await loadOrders();
  }

  Future<void> removeProductFromOrder(String orderId, String productId) async {
    final order = getOrderById(orderId);
    if (order == null) return;

    final updatedItems = order.items.where((item) => item.product.id != productId).toList();
    
    if (updatedItems.isEmpty) {
      // Si no quedan productos, eliminar el pedido completo
      await deleteOrder(orderId);
    } else {
      final updatedOrder = order.copyWith(items: updatedItems);
      await _db.updateOrder(updatedOrder);
      await loadOrders();
    }
  }
}

