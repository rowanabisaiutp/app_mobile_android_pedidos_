class CashRegister {
  final String id;
  final double initialAmount;
  final DateTime openedAt;
  final DateTime? closedAt;
  final double? finalAmount;
  final bool isOpen;

  CashRegister({
    required this.id,
    required this.initialAmount,
    required this.openedAt,
    this.closedAt,
    this.finalAmount,
    this.isOpen = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'initialAmount': initialAmount,
        'openedAt': openedAt.toIso8601String(),
        'closedAt': closedAt?.toIso8601String(),
        'finalAmount': finalAmount,
        'isOpen': isOpen ? 1 : 0,
      };

  factory CashRegister.fromJson(Map<String, dynamic> json) => CashRegister(
        id: json['id'],
        initialAmount: json['initialAmount'].toDouble(),
        openedAt: DateTime.parse(json['openedAt']),
        closedAt: json['closedAt'] != null ? DateTime.parse(json['closedAt']) : null,
        finalAmount: json['finalAmount']?.toDouble(),
        isOpen: json['isOpen'] == 1,
      );

  CashRegister copyWith({
    String? id,
    double? initialAmount,
    DateTime? openedAt,
    DateTime? closedAt,
    double? finalAmount,
    bool? isOpen,
  }) =>
      CashRegister(
        id: id ?? this.id,
        initialAmount: initialAmount ?? this.initialAmount,
        openedAt: openedAt ?? this.openedAt,
        closedAt: closedAt ?? this.closedAt,
        finalAmount: finalAmount ?? this.finalAmount,
        isOpen: isOpen ?? this.isOpen,
      );
}

