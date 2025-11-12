class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return null;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(value) ? null : 'Email inválido';
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return null;
    final phoneRegex = RegExp(r'^\d{10}$');
    return phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s\-\(\)]'), '')) ? null : 'Teléfono inválido';
  }

  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) return 'Precio requerido';
    final price = double.tryParse(value);
    return price != null && price >= 0 ? null : 'Precio inválido';
  }

  static String? validateQuantity(String? value) {
    if (value == null || value.isEmpty) return 'Cantidad requerida';
    final quantity = int.tryParse(value);
    return quantity != null && quantity > 0 ? null : 'Cantidad inválida';
  }
}

