import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import '../utils/format_helper.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/filter_widget.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<TransactionModel> _allTransactions = [];
  List<TransactionModel> _filteredTransactions = [];
  bool _isLoading = true;
  String _selectedType = 'All';
  String _selectedCategory = 'All';
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions = await StorageService.loadTransactions();
    transactions.sort((a, b) => b.date.compareTo(a.date));
    setState(() {
      _allTransactions = transactions;
      _filteredTransactions = List.from(transactions);
      _isLoading = false;
    });
  }

  void _applyFilters() {
    List<TransactionModel> filtered = List.from(_allTransactions);

    if (_selectedType != 'All') {
      filtered = filtered
          .where((tx) => tx.type.toLowerCase() == _selectedType.toLowerCase())
          .toList();
    }

    if (_selectedCategory.isNotEmpty && _selectedCategory != 'All') {
      filtered = filtered
          .where((tx) => tx.category.toLowerCase().contains(_selectedCategory.toLowerCase()))
          .toList();
    }

    if (_selectedDateRange != null) {
      filtered = filtered.where((tx) {
        return tx.date.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
            tx.date.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    filtered.sort((a, b) => b.date.compareTo(a.date));

    setState(() {
      _filteredTransactions = filtered;
    });
  }

  void _onTypeChanged(String value) {
    setState(() {
      _selectedType = value;
    });
    _applyFilters();
  }

  void _onCategoryChanged(String value) {
    setState(() {
      _selectedCategory = value;
    });
    _applyFilters();
  }

  void _onDateRangeChanged(DateTimeRange? range) {
    setState(() {
      _selectedDateRange = range;
    });
    _applyFilters();
  }

  void _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final updated = _allTransactions.where((tx) => tx.id != id).toList();
      await StorageService.saveAllTransactions(updated);
      setState(() {
        _allTransactions = updated;
        _applyFilters();
      });
    }
  }

  void _showTransactionDetails(TransactionModel transaction) {
    Navigator.pushNamed(
      context,
      '/transaction_detail',
      arguments: transaction,
    );
  }

  void _showEditDialog(TransactionModel transaction) {
    final amountController = TextEditingController(text: transaction.amount.toString());
    final noteController = TextEditingController(text: transaction.note ?? '');
    String type = transaction.type;
    String category = transaction.category;
    DateTime selectedDate = transaction.date;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Transaction"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Amount"),
                ),
                DropdownButtonFormField<String>(
                  value: type,
                  items: ['Income', 'Expense']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => type = value);
                  },
                  decoration: const InputDecoration(labelText: "Type"),
                ),
                TextFormField(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: "Category"),
                  onChanged: (val) => category = val,
                ),
                TextFormField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: "Note"),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text("Date: "),
                    Text(FormatHelper.formatDate(selectedDate)),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                    )
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final edited = TransactionModel(
                  id: transaction.id,
                  amount: double.tryParse(amountController.text) ?? transaction.amount,
                  type: type,
                  category: category,
                  date: selectedDate,
                  note: noteController.text,
                );

                final index = _allTransactions.indexWhere((tx) => tx.id == transaction.id);
                if (index != -1) {
                  _allTransactions[index] = edited;
                  await StorageService.saveAllTransactions(_allTransactions);
                  _applyFilters();
                  Navigator.of(context).pop();
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _confirmClearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Transactions?'),
        content: const Text('Are you sure you want to delete all transaction history? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.saveAllTransactions([]);
      setState(() {
        _allTransactions.clear();
        _filteredTransactions.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transaction History"),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _selectedType = 'All';
                _selectedCategory = 'All';
                _selectedDateRange = null;
              });
              _loadTransactions();
            },
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Widget at the top
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilterWidget(
                selectedType: _selectedType,
                selectedCategory: _selectedCategory,
                selectedDateRange: _selectedDateRange,
                onTypeChanged: _onTypeChanged,
                onCategoryChanged: _onCategoryChanged,
                onDateRangeSelected: _onDateRangeChanged,
              ),
            ),
            // Transaction List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions found',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final transaction = _filteredTransactions[index];
                            return TransactionTile(
                              transaction: transaction,
                              onTap: () => _showTransactionDetails(transaction),
                              onDelete: () => _confirmDelete(transaction.id),
                            );
                          },
                        ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ElevatedButton.icon(
                onPressed: _allTransactions.isEmpty ? null : _confirmClearAll,
                icon: const Icon(Icons.delete_forever),
                label: const Text("Clear All History"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
