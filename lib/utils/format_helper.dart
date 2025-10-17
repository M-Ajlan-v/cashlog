import 'package:intl/intl.dart';
import '../models/debt_transaction.dart';

class FormatHelper {
  static String formatCurrency(double amount) {
    final format = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    return format.format(amount);
  }

  static String formatDate(DateTime date) {
    final format = DateFormat('MMMM dd, yyyy');
    return format.format(date);
  }

  /// Returns a label like "They owe you ₹500", "You owe them ₹200", "Settled up"
  static String getDebtLabel(double balance) {
    if (balance > 0) {
      return "They owe you ${formatCurrency(balance)}";  // Positive balance, they owe you
    } else if (balance < 0) {
      return "You owe them ${formatCurrency(-balance)}"; // Negative balance, you owe them
    } else {
      return "Settled up"; // Zero balance, both are even
    }
  }
}
