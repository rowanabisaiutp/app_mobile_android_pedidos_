import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/order_controller.dart';
import 'controllers/product_controller.dart';
import 'controllers/customer_controller.dart';
import 'controllers/cash_register_controller.dart';
import 'controllers/category_controller.dart';
import 'controllers/user_controller.dart';
import 'models/user.dart';
import 'views/home_view.dart';
import 'views/cash/open_cash_register_view.dart';
import 'views/auth/role_selection_view.dart';
import 'views/delivery/delivery_home_view.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => CashRegisterController()),
        ChangeNotifierProvider(create: (_) => OrderController()),
        ChangeNotifierProvider(create: (_) => ProductController()),
        ChangeNotifierProvider(create: (_) => CustomerController()),
        ChangeNotifierProvider(create: (_) => CategoryController()),
      ],
      child: MaterialApp(
        title: 'Sistema de Pedidos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const AppInitializer(),
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<UserController, CashRegisterController>(
      builder: (context, userController, cashController, child) {
        // Si no hay usuario seleccionado, mostrar selección de rol
        if (!userController.isLoggedIn) {
          return const RoleSelectionView();
        }
        
        print('🔄 Usuario: ${userController.currentUser?.getRoleLabel()}');
        
        // Si es repartidor, mostrar vista de entregas directamente
        if (userController.currentUser?.role == UserRole.delivery) {
          return const DeliveryHomeView();
        }
        
        // Para administradores, verificar estado de caja
        print('🔄 Estado de caja: ${cashController.hasOpenRegister ? "ABIERTA" : "CERRADA"}');
        
        // Si hay caja abierta, mostrar home
        if (cashController.hasOpenRegister) {
          return const HomeView();
        }
        // Si no hay caja abierta, mostrar vista de apertura
        return const OpenCashRegisterView();
      },
    );
  }
}
