import 'customer.dart';
import 'order_item.dart';

enum OrderStatus { pending, confirmed, delivered, cancelled }

class Order {
  final String id;
  final Customer customer;
  final List<OrderItem> items;
  final DateTime createdAt;
  final OrderStatus status;
  final String? notes;
  final DateTime? deliveryTime;

  Order({
    required this.id,
    required this.customer,
    required this.items,
    required this.createdAt,
    this.status = OrderStatus.pending,
    this.notes,
    this.deliveryTime,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);
  double get totalDiscount => items.fold(0.0, (sum, item) => sum + (item.discount ?? 0.0));
  double get total => items.fold(0.0, (sum, item) => sum + item.total);

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customer.toJson(),
        'items': items.map((item) => item.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'notes': notes,
        'deliveryTime': deliveryTime?.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'],
        customer: Customer.fromJson(json['customer']),
        items: (json['items'] as List).map((item) => OrderItem.fromJson(item)).toList(),
        createdAt: DateTime.parse(json['createdAt']),
        status: OrderStatus.values.firstWhere((e) => e.name == json['status']),
        notes: json['notes'],
        deliveryTime: json['deliveryTime'] != null ? DateTime.parse(json['deliveryTime']) : null,
      );

  Order copyWith({
    String? id,
    Customer? customer,
    List<OrderItem>? items,
    DateTime? createdAt,
    OrderStatus? status,
    String? notes,
    DateTime? deliveryTime,
  }) =>
      Order(
        id: id ?? this.id,
        customer: customer ?? this.customer,
        items: items ?? this.items,
        createdAt: createdAt ?? this.createdAt,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        deliveryTime: deliveryTime ?? this.deliveryTime,
      );
}

