class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime billDate;
  final DateTime dueDate;
  final String? imagePath;
  bool isPaid;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.billDate,
    required this.dueDate,
        this.imagePath,
    this.isPaid = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'billDate': billDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'isPaid': isPaid,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      billDate: DateTime.parse(json['billDate'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }

  Bill copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? billDate,
    DateTime? dueDate,
    bool? isPaid,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      billDate: billDate ?? this.billDate,
      dueDate: dueDate ?? this.dueDate,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}