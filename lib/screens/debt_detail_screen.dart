import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/debt_person.dart';
import '../models/debt_transaction.dart';
import '../services/storage_service.dart';
import '../utils/format_helper.dart';
import '../screens/edit_debt_screen.dart';

class DebtDetailScreen extends StatefulWidget {
  final DebtPerson debtPerson;

  const DebtDetailScreen({Key? key, required this.debtPerson}) : super(key: key);

  @override
  _DebtDetailScreenState createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends State<DebtDetailScreen> {
  late DebtPerson debtPerson;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime _date = DateTime.now();
  String _selectedTransactionType = 'new';

  @override
  void initState() {
    super.initState();
    debtPerson = widget.debtPerson;
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  void _showAddTransactionDialog(bool isIGave) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditDebtScreen(
          debtPerson: debtPerson,
          isIGave: isIGave,
        ),
      ),
    );

    if (result == true) {
      setState(() {
        // Refresh the UI
      });
    }
  }

  void _addDebtTransaction(bool isIGave, String transactionType) async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    DebtTransactionType type;
    if (isIGave) {
      type = transactionType == 'new' ? DebtTransactionType.lent : DebtTransactionType.repaid;
    } else {
      type = transactionType == 'new' ? DebtTransactionType.borrowed : DebtTransactionType.received;
    }

    final newTransaction = DebtTransaction(
      id: const Uuid().v4(),
      amount: amount,
      date: _date,
      note: _noteController.text.trim(),
      type: type,
    );

    // Add the transaction to the person's list
    debtPerson.addTransaction(newTransaction);

    // Save the updated person
    await StorageService.saveDebtPerson(debtPerson);

    // Refresh the UI
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${type.name.toUpperCase()} transaction added successfully')),
    );

    // Return true to indicate changes were made
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${debtPerson.name}\'s History'),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                Text(
                  FormatHelper.getDebtLabel(debtPerson.netBalance),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total Transactions: ${debtPerson.transactions.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: debtPerson.transactions.isEmpty
                ? const Center(child: Text('No transactions yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: debtPerson.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = debtPerson.transactions[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tx.type == DebtTransactionType.lent
                                  ? Colors.green.withOpacity(0.1)
                                  : tx.type == DebtTransactionType.borrowed
                                      ? Colors.red.withOpacity(0.1)
                                      : Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              tx.type == DebtTransactionType.lent
                                  ? Icons.arrow_upward
                                  : tx.type == DebtTransactionType.borrowed
                                      ? Icons.arrow_downward
                                      : tx.type == DebtTransactionType.repaid
                                          ? Icons.check
                                          : Icons.refresh,
                              color: tx.type == DebtTransactionType.lent
                                  ? Colors.green
                                  : tx.type == DebtTransactionType.borrowed
                                      ? Colors.red
                                      : Theme.of(context).primaryColor,
                            ),
                          ),
                          title: Text(
                            '${tx.type.displayText}: ${FormatHelper.formatCurrency(tx.amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: tx.type == DebtTransactionType.lent || tx.type == DebtTransactionType.repaid
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(FormatHelper.formatDate(tx.date)),
                              if (tx.note.isNotEmpty) Text('Note: ${tx.note}'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                    onPressed: () => _showAddTransactionDialog(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'I GAVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                    onPressed: () => _showAddTransactionDialog(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'I GOT',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}