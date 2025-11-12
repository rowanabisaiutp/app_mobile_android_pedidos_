import 'dart:math';

class IdGenerator {
  static String generate([String prefix = '']) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return '$prefix$timestamp$random';
  }

  static String generateOrderId() => generate('ORD');
  static String generateProductId() => generate('PRD');
  static String generateCustomerId() => generate('CST');
  static String generateCategoryId() => generate('CAT');
}

