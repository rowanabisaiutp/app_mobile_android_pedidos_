import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/user_controller.dart';
import '../utils/app_theme.dart';
import '../utils/message_helper.dart';
import 'orders/order_list_view.dart';
import 'products/product_list_view.dart';
import 'reports/reports_view.dart';
import 'cash/close_cash_register_view.dart';
import 'categories/category_list_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const OrderListView(),
    const ProductListView(),
    const CategoryListView(),
    const ReportsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();
    
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sistema de Pedidos', style: TextStyle(fontSize: 16)),
            Text(
              userController.currentUser?.getRoleLabel() ?? '',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cambiar Rol',
            onPressed: () => _logout(context),
          ),
          IconButton(
            icon: const Icon(Icons.lock_clock),
            tooltip: 'Cerrar Caja',
            onPressed: () => _showCloseCashDialog(context),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.receipt_long, 'Pedidos', 0),
                _buildNavItem(Icons.inventory_2, 'Productos', 1),
                _buildNavItem(Icons.category, 'Categorías', 2),
                _buildNavItem(Icons.bar_chart, 'Reportes', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCloseCashDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CloseCashRegisterView()),
    );
  }

  void _logout(BuildContext context) async {
    final confirm = await MessageHelper.showConfirmDialog(
      context,
      title: '¿Cambiar de rol?',
      message: 'Volverás a la pantalla de selección de rol',
      confirmText: 'Cambiar',
    );
    if (confirm == true && context.mounted) {
      await context.read<UserController>().logout();
    }
  }
}

