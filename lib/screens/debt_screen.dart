import 'package:flutter/material.dart';
import '../models/debt_person.dart';
import '../services/storage_service.dart';
import '../widgets/debt_card.dart';
import '../widgets/debt_filter_widget.dart';
import '../services/debt_service.dart';
import '../utils/format_helper.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({Key? key}) : super(key: key);

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  List<DebtPerson> _debts = [];
  String _selectedType = 'All';
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDebts();
  }

  Future<void> _loadDebts() async {
    setState(() => _isLoading = true);
    try {
      final debts = await StorageService.loadDebtPeople();
      setState(() {
        _debts = debts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading debts: $e')),
        );
      }
    }
  }

  List<DebtPerson> _getFilteredDebts() {
    return _debts.where((debt) {
      // Filter by type
      if (_selectedType != 'All') {
        final isDebt = debt.netBalance < 0;
        if (_selectedType == 'Debt' && !isDebt) return false;
        if (_selectedType == 'Credit' && isDebt) return false;
      }

      // Filter by name
      if (_searchQuery.isNotEmpty) {
        if (!debt.name.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }

      // Filter by date range
      if (_selectedDateRange != null) {
        final hasTransactionInRange = debt.transactions.any((transaction) {
          final transactionDate = transaction.date;
          return transactionDate.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
              transactionDate.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
        });
        if (!hasTransactionInRange) return false;
      }

      return true;
    }).toList();
  }

  void _navigateToAddDebt() {
    Navigator.pushNamed(context, '/add_debt');
  }

  void _navigateToDetails(DebtPerson person) async {
    await Navigator.pushNamed(
      context,
      '/debt_detail',
      arguments: person,
    );
    
    // Always refresh the debt list when returning from details
    _loadDebts();
  }

  void _deletePerson(DebtPerson person) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Record"),
        content: Text("Are you sure you want to delete ${person.name}'s debt history?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await DebtService.deleteDebt(person.name);
        _loadDebts();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting debt: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredDebts = _getFilteredDebts();
    
    // Calculate total amounts
    double totalToGive = 0;
    double totalToReceive = 0;
    
    for (var debt in _debts) {
      if (debt.netBalance < 0) {
        totalToGive += debt.netBalance.abs();
      } else if (debt.netBalance > 0) {
        totalToReceive += debt.netBalance;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debts'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDebts,
          ),
        ],
        elevation: 0,
        backgroundColor: const Color(0xFF283C93),  // App's primary blue color
      ),
      body: Column(
        children: [
          // Summary Tiles
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        'To Give',
                        totalToGive,
                        Colors.red,
                        Icons.arrow_downward,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'To Receive',
                        totalToReceive,
                        Colors.green,
                        Icons.arrow_upward,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DebtFilterWidget(
                  selectedType: _selectedType,
                  searchQuery: _searchQuery,
                  selectedDateRange: _selectedDateRange,
                  onTypeChanged: (value) => setState(() => _selectedType = value),
                  onSearchChanged: (value) => setState(() => _searchQuery = value),
                  onDateRangeSelected: (value) => setState(() => _selectedDateRange = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredDebts.isEmpty
                ? SingleChildScrollView(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No debts found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredDebts.length,
              itemBuilder: (context, index) {
                final debt = filteredDebts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DebtCard(
                    debt: debt,
                    onTap: () => _navigateToDetails(debt),
                    onDelete: () => _deletePerson(debt),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: _navigateToAddDebt,
              icon: const Icon(Icons.add),
              label: const Text("Add Debt"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            FormatHelper.formatCurrency(amount),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}