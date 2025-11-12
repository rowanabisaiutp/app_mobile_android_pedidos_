import 'package:flutter/foundation.dart';
import '../models/customer.dart';
import '../database/database_helper.dart';

class CustomerController extends ChangeNotifier {
  List<Customer> _customers = [];
  final _db = DatabaseHelper.instance;

  List<Customer> get customers => List.unmodifiable(_customers);

  CustomerController() {
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    _customers = await _db.getAllCustomers();
    notifyListeners();
  }

  Future<void> addCustomer(Customer customer) async {
    await _db.insertCustomer(customer);
    await loadCustomers();
  }

  Future<void> updateCustomer(String id, Customer customer) async {
    await loadCustomers();
  }

  Future<void> deleteCustomer(String id) async {
    await loadCustomers();
  }

  Customer? getCustomerById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Customer> searchCustomers(String query) =>
      _customers.where((c) => c.name.toLowerCase().contains(query.toLowerCase())).toList();
}

