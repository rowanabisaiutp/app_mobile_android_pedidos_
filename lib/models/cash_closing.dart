class CashClosing {
  final String id;
  final DateTime date;
  final double initialAmount;
  final double finalAmount;
  final double sales;
  final double expectedAmount;
  final double difference;
  final int totalOrders;

  CashClosing({
    required this.id,
    required this.date,
    required this.initialAmount,
    required this.finalAmount,
    required this.sales,
    required this.expectedAmount,
    required this.difference,
    required this.totalOrders,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'initialAmount': initialAmount,
        'finalAmount': finalAmount,
        'sales': sales,
        'expectedAmount': expectedAmount,
        'difference': difference,
        'totalOrders': totalOrders,
      };

  factory CashClosing.fromJson(Map<String, dynamic> json) => CashClosing(
        id: json['id'],
        date: DateTime.parse(json['date']),
        initialAmount: json['initialAmount'].toDouble(),
        finalAmount: json['finalAmount'].toDouble(),
        sales: json['sales'].toDouble(),
        expectedAmount: json['expectedAmount'].toDouble(),
        difference: json['difference'].toDouble(),
        totalOrders: json['totalOrders'],
      );
}

