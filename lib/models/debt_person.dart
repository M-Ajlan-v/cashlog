import 'debt_transaction.dart';
class DebtPerson {
  final String id;  // Named parameter for id
  final String name;
  List<DebtTransaction> transactions;  // Remove final to make it mutable

  DebtPerson({
    required this.id,  // Make sure the `id` is required here
    required this.name,
    required this.transactions,
  });

  // Add a method to add transactions
  void addTransaction(DebtTransaction transaction) {
    transactions.add(transaction);
  }

  double get netBalance {
    double total = 0;
    for (var t in transactions) {
      total += t.type == DebtTransactionType.lent
          ? t.amount
          : -t.amount;
    }
    return total;
  }

  Map<String, dynamic> toJson() => {
    'id': id,  // Ensure id is included when converting to JSON
    'name': name,
    'transactions': transactions.map((t) => t.toJson()).toList(),
  };

  factory DebtPerson.fromJson(Map<String, dynamic> json) => DebtPerson(
    id: json['id'],  // Ensure id is fetched correctly from JSON
    name: json['name'],
    transactions: (json['transactions'] as List)
        .map((t) => DebtTransaction.fromJson(t))
        .toList(),
  );
}
