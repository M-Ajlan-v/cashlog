import 'package:uuid/uuid.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction.dart';
import '../models/debt_person.dart';
import '../models/debt_transaction.dart';
import 'database_helper.dart';

class StorageService {
  static final DatabaseHelper _db = DatabaseHelper();

  // ------------------- TRANSACTIONS -------------------

  static Future<void> saveTransaction(TransactionModel transaction) async {
    await _db.insertTransaction(transaction);
  }

  static Future<List<TransactionModel>> loadTransactions() async {
    return await _db.getTransactions();
  }

  static Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
  }

  static Future<void> saveAllTransactions(List<TransactionModel> transactions) async {
    // Since we're using SQLite now, we'll handle this differently
    // First, clear all transactions
    final db = await _db.database;
    await db.delete('transactions');
    
    // Then insert all transactions in a single transaction
    await db.transaction((txn) async {
      for (var transaction in transactions) {
        await txn.insert(
          'transactions',
          transaction.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // ------------------- DEBT PEOPLE -------------------

  static Future<List<DebtPerson>> loadDebtPeople() async {
    return await _db.getDebtPeople();
  }

  static Future<void> saveDebtPerson(DebtPerson person) async {
    await _db.insertDebtPerson(person);
  }

  static Future<void> saveAllDebtPeople(List<DebtPerson> people) async {
    // Since we're using SQLite now, we'll handle this differently
    final db = await _db.database;
    await db.transaction((txn) async {
      // Clear existing data
      await txn.delete('debt_people');
      await txn.delete('debt_transactions');
      
      // Insert all people and their transactions
      for (var person in people) {
        await txn.insert(
          'debt_people',
          {
            'id': person.id,
            'name': person.name,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (var transaction in person.transactions) {
          await txn.insert(
            'debt_transactions',
            {
              ...transaction.toJson(),
              'person_id': person.id,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  // ------------------- DEBT TRANSACTIONS -------------------

  static Future<void> addDebtTransaction(String personName, DebtTransaction tx) async {
    final people = await loadDebtPeople();
    
    // Find the person or create a new one if they don't exist
    final existing = people.firstWhere(
      (p) => p.name.toLowerCase() == personName.toLowerCase(),
      orElse: () => DebtPerson(
        id: const Uuid().v4(),
        name: personName,
        transactions: [],
      ),
    );

    // Add the transaction to the person's list
    existing.transactions.add(tx);
    
    // Sort transactions by date
    existing.transactions.sort((a, b) => b.date.compareTo(a.date));
    
    // Save the updated person
    await saveDebtPerson(existing);
  }

  // ------------------- UTILITY METHODS -------------------

  static Future<void> clearAllData() async {
    await _db.clearAllData();
  }

  static Future<void> close() async {
    await _db.close();
  }
}
