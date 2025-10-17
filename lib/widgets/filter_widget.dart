import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FilterWidget extends StatelessWidget {
  final String selectedType;
  final String selectedCategory;
  final DateTimeRange? selectedDateRange;
  final Function(String) onTypeChanged;
  final Function(String) onCategoryChanged;
  final Function(DateTimeRange?) onDateRangeSelected;

  const FilterWidget({
    Key? key,
    required this.selectedType,
    required this.selectedCategory,
    required this.selectedDateRange,
    required this.onTypeChanged,
    required this.onCategoryChanged,
    required this.onDateRangeSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // First row: Heading and Date Range
          Row(
            children: [
              Text(
                'Filters',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDateRange: selectedDateRange,
                  );
                  if (picked != null) {
                    onDateRangeSelected(picked);
                  }
                },
                icon: Icon(Icons.calendar_today, color: primaryColor, size: 18),
                label: Text(
                  selectedDateRange != null
                      ? '${selectedDateRange!.start.day}/${selectedDateRange!.start.month} - ${selectedDateRange!.end.day}/${selectedDateRange!.end.month}'
                      : 'Select date Range',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: primaryColor,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  backgroundColor: primaryColor.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Second row: Type and Search field
          Row(
            children: [
              // Type dropdown
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Type',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: primaryColor.withOpacity(0.7),
                    ),
                    filled: true,
                    fillColor: primaryColor.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  dropdownColor: Colors.white,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: primaryColor,
                  ),
                  items: ['All', 'Income', 'Expense']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) onTypeChanged(value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Search field
              Expanded(
                child: TextFormField(
                  initialValue: selectedCategory != 'All' ? selectedCategory : '',
                  onChanged: onCategoryChanged,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: primaryColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Search by category',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: primaryColor.withOpacity(0.7),
                    ),
                    hintText: 'Enter category to search...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: primaryColor.withOpacity(0.5),
                    ),
                    filled: true,
                    fillColor: primaryColor.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    prefixIcon: Icon(Icons.search, color: primaryColor.withOpacity(0.7), size: 20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
