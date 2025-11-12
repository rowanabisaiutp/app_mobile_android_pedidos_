import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/user_controller.dart';
import '../../models/user.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive.dart';

class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.cardBackground, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: Responsive.padding(context, all: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: Responsive.padding(context, all: 20),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.store,
                      size: Responsive.iconSize(context, 60),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: Responsive.spacing(context, 24)),
                  Text(
                    'Sistema de Pedidos',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 28),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: Responsive.spacing(context, 12)),
                  Text(
                    'Selecciona tu rol para continuar',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 16),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: Responsive.spacing(context, 48)),
                  _RoleCard(
                    icon: Icons.admin_panel_settings,
                    title: 'Administrador',
                    description: 'Gestión completa del sistema',
                    color: AppColors.primary,
                    onTap: () => _selectRole(context, UserRole.admin),
                  ),
                  SizedBox(height: Responsive.spacing(context, 16)),
                  _RoleCard(
                    icon: Icons.delivery_dining,
                    title: 'Repartidor',
                    description: 'Gestión de entregas',
                    color: AppColors.accent,
                    onTap: () => _selectRole(context, UserRole.delivery),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectRole(BuildContext context, UserRole role) async {
    await context.read<UserController>().selectRole(role);
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: Responsive.padding(context, all: 24),
          child: Row(
            children: [
              Container(
                padding: Responsive.padding(context, all: 16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: Responsive.iconSize(context, 40)),
              ),
              SizedBox(width: Responsive.spacing(context, 16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 20),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: Responsive.spacing(context, 4)),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 14),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

