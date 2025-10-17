import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/format_helper.dart';

class IncomeExpenseScreen extends StatefulWidget {
  final List<TransactionModel> transactions;

  const IncomeExpenseScreen({
    Key? key,
    required this.transactions,
  }) : super(key: key);

  @override
  State<IncomeExpenseScreen> createState() => _IncomeExpenseScreenState();
}

class _IncomeExpenseScreenState extends State<IncomeExpenseScreen> {
  String _selectedTimeFilter = 'All Time';
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedCategory = 'All Categories';

  final List<String> _timeFilters = [
    'All Time',
    'Today',
    'This Week',
    'Last Week',
    'This Month',
    'Last Month',
    'This Year',
    'Last Year',
    'Custom Range',
  ];

  List<TransactionModel> get filteredTransactions {
    return widget.transactions.where((tx) {
      // Skip time filter if 'All Time' is selected
      if (_selectedTimeFilter == 'All Time') {
        return _selectedCategory == 'All Categories' || 
               tx.category.trim().toLowerCase() == _selectedCategory.trim().toLowerCase();
      }

      // Apply time filter for other selections
      bool passesTimeFilter = true;
      final txDate = tx.date;

      switch (_selectedTimeFilter) {
        case 'Today':
          passesTimeFilter = txDate.isToday;
          break;
        case 'This Week':
          passesTimeFilter = txDate.isThisWeek;
          break;
        case 'Last Week':
          passesTimeFilter = txDate.isLastWeek;
          break;
        case 'This Month':
          passesTimeFilter = txDate.isThisMonth;
          break;
        case 'Last Month':
          passesTimeFilter = txDate.isLastMonth;
          break;
        case 'This Year':
          passesTimeFilter = txDate.isThisYear;
          break;
        case 'Last Year':
          passesTimeFilter = txDate.isLastYear;
          break;
        case 'Custom Range':
          if (_startDate != null && _endDate != null) {
            passesTimeFilter = txDate.isAfter(_startDate!) &&
                txDate.isBefore(_endDate!.add(const Duration(days: 1)));
          }
          break;
      }

      // Apply category filter with case-insensitive and trimmed comparison
      bool passesCategoryFilter = _selectedCategory == 'All Categories' ||
          tx.category.trim().toLowerCase() == _selectedCategory.trim().toLowerCase();

      return passesTimeFilter && passesCategoryFilter;
    }).toList();
  }

  List<TransactionModel> get incomeTransactions {
    return filteredTransactions.where((tx) =>
      tx.type.toLowerCase().trim() == 'income'
    ).toList();
  }

  List<TransactionModel> get expenseTransactions {
    return filteredTransactions.where((tx) =>
      tx.type.toLowerCase().trim() == 'expense'
    ).toList();
  }

  double get totalIncome => incomeTransactions.fold(0, (sum, tx) => sum + tx.amount);
  double get totalExpense => expenseTransactions.fold(0, (sum, tx) => sum + tx.amount);
  double get netBalance => totalIncome - totalExpense;

  void _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedTimeFilter = 'All Time';
      _selectedCategory = 'All Categories';
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Income & Expense'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButton<String>(
                          value: _selectedTimeFilter,
                          isExpanded: true,
                          underline: const SizedBox(),
                          hint: const Text('Select Time'),
                          items: _timeFilters.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedTimeFilter = value!;
                              if (value == 'Custom Range') {
                                _showDateRangePicker();
                              }
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Category',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value.isEmpty ? 'All Categories' : value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.refresh, size: 20),
                        onPressed: _resetFilters,
                        tooltip: 'Reset Filters',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSummaryItem('Income', totalIncome, Colors.green),
                    _buildSummaryItem('Expense', totalExpense, Colors.red),
                  ],
                ),
              ],
            ),
          ),

          // Transaction Lists
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  // Wide screen: Side by side
                  return Row(
                    children: [
                      Expanded(child: _buildTransactionList(true)),
                      const VerticalDivider(),
                      Expanded(child: _buildTransactionList(false)),
                    ],
                  );
                } else {
                  // Narrow screen: Tabbed view
                  return DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: 'Income'),
                            Tab(text: 'Expense'),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildTransactionList(true),
                              _buildTransactionList(false),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            FormatHelper.formatCurrency(amount),
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(bool isIncome) {
    final transactions = isIncome ? incomeTransactions : expenseTransactions;

    return transactions.isEmpty
        ? Center(
            child: Text(
              'No ${isIncome ? 'income' : 'expense'} transactions',
              style: const TextStyle(fontSize: 16),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isIncome
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        FormatHelper.formatCurrency(tx.amount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                      Text(
                        tx.category,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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
          );
  }
}

// Extension methods for DateTime
extension DateTimeExtension on DateTime {
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isThisWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return isAfter(weekStart) && isBefore(weekEnd);
  }

  bool get isLastWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday + 6));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return isAfter(weekStart) && isBefore(weekEnd);
  }

  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  bool get isLastMonth {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);
    return year == lastMonth.year && month == lastMonth.month;
  }

  bool get isThisYear {
    return year == DateTime.now().year;
  }

  bool get isLastYear {
    return year == DateTime.now().year - 1;
  }
}
