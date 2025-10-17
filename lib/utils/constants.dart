const List<String> categories = [
  'Food',
  'Transport',
  'Rent',
  'Salary',
  'Shopping',
  'Bills',
  'Others',
];

const List<String> currencySymbols = ['₹', '\$', '€', '£'];
const String defaultCurrency = '₹';

/// Enum used for UI labels (not for data storage)
enum DebtActionType {
  lent,       // I gave money to someone
  got,        // I got money back from someone
  borrowed,   // I borrowed money from someone
  repaid,     // I repaid money I owed
}

/// Labels used in dropdown/selectors or summaries
const Map<DebtActionType, String> debtActionLabels = {
  DebtActionType.lent: 'I Gave',
  DebtActionType.got: 'I Got',
  DebtActionType.borrowed: 'I Borrowed',
  DebtActionType.repaid: 'I Repaid',
};

/// Quick note templates (optional helper)
const List<String> defaultDebtNotes = [
  'Lent money',
  'Received repayment',
  'Borrowed from them',
  'Repaid debt',
];
