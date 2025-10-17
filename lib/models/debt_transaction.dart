enum DebtTransactionType {
  lent,     // I gave
  borrowed, // I got
  repaid,   // I gave
  received  // I got
}

extension DebtTransactionTypeExtension on DebtTransactionType {
  String get displayText {
    switch (this) {
      case DebtTransactionType.lent:
      case DebtTransactionType.repaid:
        return 'I GAVE';
      case DebtTransactionType.borrowed:
      case DebtTransactionType.received:
        return 'I GOT';
    }
  }
}

class DebtTransaction {
  final String id;
  final double amount;
  final DateTime date;
  final String note;
  final DebtTransactionType type;

  DebtTransaction({
    required this.id,
    required this.amount,
    required this.date,
    required this.note,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
    'type': type.name,
  };

  factory DebtTransaction.fromJson(Map<String, dynamic> json) {
    return DebtTransaction(
      id: json['id'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      note: json['note'],
      type: DebtTransactionType.values.firstWhere((e) => e.name == json['type']),
    );
  }
}
