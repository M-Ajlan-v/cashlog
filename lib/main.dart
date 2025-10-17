import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/history_screen.dart';
import 'screens/debt_screen.dart';
import 'screens/add_debt_screen.dart';
import 'screens/add_debt_screen.dart'; // Ensure to import the AddDebtScreen
import 'screens/debt_detail_screen.dart';
import 'screens/transaction_detail_screen.dart';
import 'screens/edit_transaction_screen.dart';
import 'screens/splash_screen.dart';
import 'models/debt_person.dart'; // Add import for DebtPerson class
import 'models/transaction.dart';
import 'utils/page_transitions.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // ✅ Step 1: Check if this is the first run (only clear once)
  const resetKey = 'storage_reset_done';
  final alreadyReset = prefs.getBool(resetKey) ?? false;

  if (!alreadyReset) {
    await prefs.setBool(resetKey, true); // ✅ Mark as cleaned
    print('✅ SharedPreferences cleared once!');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: MaterialColor(0xFF283C93, {
          50: Color(0xFFE5E9F4),
          100: Color(0xFFBEC8E4),
          200: Color(0xFF93A3D2),
          300: Color(0xFF687EC0),
          400: Color(0xFF4762B3),
          500: Color(0xFF283C93),
          600: Color(0xFF24368B),
          700: Color(0xFF1E2E80),
          800: Color(0xFF182776),
          900: Color(0xFF0F1A64),
        }),
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF283C93),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        textTheme: GoogleFonts.poppinsTextTheme().copyWith(
          displayLarge: GoogleFonts.poppins(fontSize: 24),
          displayMedium: GoogleFonts.poppins(fontSize: 20),
          displaySmall: GoogleFonts.poppins(fontSize: 18),
          headlineMedium: GoogleFonts.poppins(fontSize: 16),
          headlineSmall: GoogleFonts.poppins(fontSize: 14),
          titleLarge: GoogleFonts.poppins(fontSize: 16),
          titleMedium: GoogleFonts.poppins(fontSize: 14),
          titleSmall: GoogleFonts.poppins(fontSize: 12),
        ),
      ),
      initialRoute: '/splash',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/splash':
            return CustomPageRoute(
              settings: settings,
              child: const SplashScreen(),
            );
          case '/home':
            return CustomPageRoute(
              settings: settings,
              child: const HomeScreen(),
            );
          case '/add_transaction':
            return CustomPageRoute(
              settings: settings,
              child: const AddTransactionScreen(),
            );
          case '/history':
            return CustomPageRoute(
              settings: settings,
              child: const HistoryScreen(),
            );
          case '/debt':
            return CustomPageRoute(
              settings: settings,
              child: const DebtScreen(),
            );
          case '/debt_detail':
            final person = settings.arguments as DebtPerson;
            return CustomPageRoute(
              settings: settings,
              child: DebtDetailScreen(debtPerson: person),
            );
          case '/add_debt':
            return CustomPageRoute(
              settings: settings,
              child: const AddDebtScreen(),
            );
          case '/transaction_detail':
            final transaction = settings.arguments as TransactionModel;
            return CustomPageRoute(
              settings: settings,
              child: TransactionDetailScreen(transaction: transaction),
            );
          case '/edit_transaction':
            final transaction = settings.arguments as TransactionModel;
            return CustomPageRoute(
              settings: settings,
              child: EditTransactionScreen(transaction: transaction),
            );
          default:
            return CustomPageRoute(
              settings: settings,
              child: const HomeScreen(),
            );
        }
      },
    );
  }
}
