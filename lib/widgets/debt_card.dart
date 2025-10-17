import 'package:flutter/material.dart';
import '../models/debt_person.dart';
import '../utils/format_helper.dart'; // Import FormatHelper

class DebtCard extends StatelessWidget {
  final DebtPerson debt;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const DebtCard({
    Key? key,
    required this.debt,
    required this.onDelete,
    required this.onTap,
  }) : super(key: key);

  String _getDebtMessage() {
    if (debt.netBalance == 0) {
      return 'No pending balance';
    }
    final amount = debt.netBalance.abs().toStringAsFixed(2);
    return debt.netBalance > 0
        ? 'They owe you ₹$amount'
        : 'You owe them ₹$amount';
  }

  @override
  Widget build(BuildContext context) {
    // Determine the color based on the net balance
    final Color balanceColor = debt.netBalance > 0 
        ? Colors.green 
        : debt.netBalance < 0 
            ? Colors.red 
            : Colors.grey;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      debt.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDebtMessage(),
                      style: TextStyle(
                        fontSize: 16,
                        color: balanceColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
