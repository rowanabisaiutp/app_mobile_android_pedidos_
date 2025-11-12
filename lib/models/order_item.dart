import 'product.dart';

class OrderItem {
  final Product product;
  final int quantity;
  final double? discount;

  OrderItem({
    required this.product,
    required this.quantity,
    this.discount = 0.0,
  });

  double get subtotal => product.price * quantity;
  double get total => subtotal - (discount ?? 0.0);

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        'discount': discount,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        product: Product.fromJson(json['product']),
        quantity: json['quantity'],
        discount: json['discount']?.toDouble(),
      );

  OrderItem copyWith({Product? product, int? quantity, double? discount}) =>
      OrderItem(
        product: product ?? this.product,
        quantity: quantity ?? this.quantity,
        discount: discount ?? this.discount,
      );
}

