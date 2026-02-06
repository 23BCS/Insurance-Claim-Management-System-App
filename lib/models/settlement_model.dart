
class ClaimSettlement {
  final String id;
  final double amount;
  final DateTime date;
  final String description;

  ClaimSettlement({
    required this.id,
    required this.amount,
    required this.date,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
    };
  }

  factory ClaimSettlement.fromJson(Map<String, dynamic> json) {
    return ClaimSettlement(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String,
    );
  }
}