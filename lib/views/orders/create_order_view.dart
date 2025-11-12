import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../models/customer.dart';
import '../../utils/id_generator.dart';
import '../../utils/validators.dart';
import '../../utils/app_theme.dart';
import '../../utils/message_helper.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_text_field.dart';
import 'select_products_view.dart';

class CreateOrderView extends StatefulWidget {
  const CreateOrderView({super.key});

  @override
  State<CreateOrderView> createState() => _CreateOrderViewState();
}

class _CreateOrderViewState extends State<CreateOrderView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _deliveryTime;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_formKey.currentState!.validate()) {
      final customer = Customer(
        id: IdGenerator.generateCustomerId(),
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
      );
      
      context.read<OrderController>().createOrder(
        customer,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        deliveryTime: _deliveryTime,
      );
      context.read<CustomerController>().addCustomer(customer);
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SelectProductsView()),
      );
    } else {
      MessageHelper.showError(context, 'Por favor completa los campos requeridos');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Pedido', style: TextStyle(fontWeight: FontWeight.bold)),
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
                        Icon(Icons.person, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Información del Cliente',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '* Campo requerido',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nombre *',
                      icon: Icons.person_outline,
                      validator: (v) => Validators.validateRequired(v, 'Nombre'),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _phoneController,
                      label: 'Teléfono (opcional)',
                      hint: 'Ej: 1234567890',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _emailController,
                      label: 'Email (opcional)',
                      hint: 'ejemplo@correo.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _addressController,
                      label: 'Dirección (opcional)',
                      hint: 'Calle, número, colonia',
                      icon: Icons.location_on_outlined,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.note, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Notas del Pedido',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _notesController,
                      label: 'Notas adicionales',
                      hint: 'Instrucciones especiales, preferencias, etc.',
                      icon: Icons.edit_note,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    _buildDeliveryTimeSelector(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _continue,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Continuar a Productos'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hora de Entrega',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDeliveryTime,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _deliveryTime != null 
                        ? 'Entrega: ${Formatters.formatTime(_deliveryTime!)}'
                        : 'Seleccionar hora de entrega (opcional)',
                    style: TextStyle(
                      color: _deliveryTime != null ? Colors.white : AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (_deliveryTime != null)
                  Icon(Icons.clear, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _selectDeliveryTime() async {
    if (_deliveryTime != null) {
      setState(() => _deliveryTime = null);
      return;
    }

    final now = DateTime.now();
    final hourController = TextEditingController(text: '${(now.hour % 12 == 0 ? 12 : now.hour % 12).toString().padLeft(2, '0')}');
    final minuteController = TextEditingController(text: '00');
    bool isPM = now.hour >= 12;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Seleccionar Hora de Entrega'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: hourController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: '12',
                        hintStyle: TextStyle(color: Colors.white38),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          final hour = int.tryParse(value);
                          if (hour != null && (hour < 1 || hour > 12)) {
                            hourController.text = '12';
                            hourController.selection = TextSelection.fromPosition(
                              TextPosition(offset: hourController.text.length),
                            );
                          }
                        }
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(':', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: minuteController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: '00',
                        hintStyle: TextStyle(color: Colors.white38),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          final minute = int.tryParse(value);
                          if (minute != null && minute > 59) {
                            minuteController.text = '59';
                            minuteController.selection = TextSelection.fromPosition(
                              TextPosition(offset: minuteController.text.length),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('AM', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    selected: !isPM,
                    onSelected: (selected) {
                      setDialogState(() {
                        isPM = false;
                      });
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.cardBackground,
                    labelStyle: TextStyle(color: !isPM ? Colors.white : Colors.white70),
                  ),
                  const SizedBox(width: 16),
                  ChoiceChip(
                    label: const Text('PM', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    selected: isPM,
                    onSelected: (selected) {
                      setDialogState(() {
                        isPM = true;
                      });
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.cardBackground,
                    labelStyle: TextStyle(color: isPM ? Colors.white : Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final hour = int.tryParse(hourController.text) ?? 12;
                final minute = int.tryParse(minuteController.text) ?? 0;
                
                if (hour < 1 || hour > 12 || minute < 0 || minute > 59) {
                  MessageHelper.showError(context, 'Hora o minuto inválido');
                  return;
                }
                
                int hour24 = hour;
                if (isPM && hour != 12) {
                  hour24 = hour + 12;
                } else if (!isPM && hour == 12) {
                  hour24 = 0;
                }
                
                Navigator.pop(context, {'hour': hour24, 'minute': minute});
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        result['hour']!,
        result['minute']!,
      );
      
      if (selectedDateTime.isAfter(now)) {
        setState(() => _deliveryTime = selectedDateTime);
      } else {
        if (mounted) {
          MessageHelper.showWarning(context, 'La hora de entrega debe ser en el futuro');
        }
      }
    }
  }
}
