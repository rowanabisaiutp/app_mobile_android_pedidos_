import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class UserController extends ChangeNotifier {
  User? _currentUser;
  final _db = DatabaseHelper.instance;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isDelivery => _currentUser?.role == UserRole.delivery;

  UserController() {
    loadUser();
  }

  Future<void> loadUser() async {
    _currentUser = await _db.getCurrentUser();
    notifyListeners();
  }

  Future<void> selectRole(UserRole role) async {
    final user = User(
      id: 'U${DateTime.now().millisecondsSinceEpoch}',
      name: role == UserRole.admin ? 'Administrador' : 'Repartidor',
      role: role,
    );
    await _db.clearUsers();
    await _db.insertUser(user);
    await loadUser();
  }

  Future<void> logout() async {
    await _db.clearUsers();
    _currentUser = null;
    notifyListeners();
  }
}

