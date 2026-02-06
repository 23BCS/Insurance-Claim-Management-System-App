class Advance {
  final String id;
  final String name;
  final double amount;
  final DateTime date;
  final bool isPaid;

  Advance({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    this.isPaid = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String(),
      'isPaid': isPaid,
    };
  }

  factory Advance.fromJson(Map<String, dynamic> json) {
    return Advance(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }

  Advance copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    bool? isPaid,
  }) {
    return Advance(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}


