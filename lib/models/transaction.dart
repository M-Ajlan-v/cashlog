
// models/transaction.dart
class TransactionModel {
  final String id;
  final double amount;
  final DateTime date;
  final String category;
  final String type; // 'Income' or 'Expense'
  final String note;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.date,
    required this.category,
    required this.type,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category,
    'type': type,
    'note': note,
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      category: json['category'],
      type: json['type'],
      note: json['note'] ?? '',
    );
  }
}
