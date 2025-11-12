import 'package:flutter/foundation.dart';
import '../models/cash_register.dart';
import '../models/cash_closing.dart';
import '../database/database_helper.dart';
import 'order_controller.dart';

class CashRegisterController extends ChangeNotifier {
  CashRegister? _currentRegister;
  List<CashClosing> _closings = [];
  final _db = DatabaseHelper.instance;
  OrderController? _orderController;

  CashRegister? get currentRegister => _currentRegister;
  bool get hasOpenRegister => _currentRegister?.isOpen ?? false;
  List<CashClosing> get closings => List.unmodifiable(_closings);

  CashRegisterController() {
    loadCurrentRegister();
    loadClosings();
  }

  void setOrderController(OrderController controller) {
    _orderController = controller;
  }

  Future<void> loadCurrentRegister() async {
    _currentRegister = await _db.getCurrentCashRegister();
    notifyListeners();
  }

  Future<void> loadClosings() async {
    _closings = await _db.getAllCashClosings();
    notifyListeners();
  }

  Future<void> openRegister(double initialAmount) async {
    final register = CashRegister(
      id: 'CR${DateTime.now().millisecondsSinceEpoch}',
      initialAmount: initialAmount,
      openedAt: DateTime.now(),
    );
    
    await _db.insertCashRegister(register);
    await loadCurrentRegister();
  }

  Future<void> closeRegister(double finalAmount, double sales, int totalOrders) async {
    if (_currentRegister == null) return;
    
    final expectedAmount = _currentRegister!.initialAmount + sales;
    final difference = finalAmount - expectedAmount;

    // Guardar el corte de caja
    final closing = CashClosing(
      id: 'CL${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      initialAmount: _currentRegister!.initialAmount,
      finalAmount: finalAmount,
      sales: sales,
      expectedAmount: expectedAmount,
      difference: difference,
      totalOrders: totalOrders,
    );

    await _db.insertCashClosing(closing);

    // Archivar los pedidos actuales antes de eliminarlos
    if (_orderController != null && _orderController!.orders.isNotEmpty) {
      await _db.archiveOrdersForClosing(closing.id, _orderController!.orders);
    }

    // Cerrar el registro actual
    final closedRegister = _currentRegister!.copyWith(
      closedAt: DateTime.now(),
      finalAmount: finalAmount,
      isOpen: false,
    );
    
    await _db.updateCashRegister(closedRegister);
    
    // Limpiar todos los pedidos
    if (_orderController != null) {
      await _orderController!.clearAllOrders();
    }
    
    _currentRegister = null;
    await loadClosings();
    notifyListeners();
  }

  Future<List<CashClosing>> getClosingsByDateRange(DateTime start, DateTime end) async {
    return await _db.getCashClosingsByDateRange(start, end);
  }

  Future<void> deleteClosing(String closingId) async {
    await _db.deleteCashClosing(closingId);
    await loadClosings();
  }
}


