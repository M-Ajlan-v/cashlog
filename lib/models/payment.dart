// models/payment.dart

class Payment {
  final String id;
  final double amount;
  final DateTime date;
  final String note;

  Payment({
    required this.id,
    required this.amount,
    required this.date,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: json['id'],
    amount: json['amount'],
    date: DateTime.parse(json['date']),
    note: json['note'],
  );
}
