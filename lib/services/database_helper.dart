import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/debt_person.dart';
import '../models/debt_transaction.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'ledgerx.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Transactions table
    await db.execute('''
      CREATE TABLE transactions(
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL,
        type TEXT NOT NULL,
        note TEXT
      )
    ''');

    // Debt people table
    await db.execute('''
      CREATE TABLE debt_people(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    // Debt transactions table
    await db.execute('''
      CREATE TABLE debt_transactions(
        id TEXT PRIMARY KEY,
        person_id TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        type TEXT NOT NULL,
        FOREIGN KEY (person_id) REFERENCES debt_people (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_transactions_date ON transactions(date)');
    await db.execute('CREATE INDEX idx_debt_transactions_person ON debt_transactions(person_id)');
    await db.execute('CREATE INDEX idx_debt_transactions_date ON debt_transactions(date)');
  }

  // Transaction methods
  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    await db.insert(
      'transactions',
      transaction.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TransactionModel>> getTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('transactions');
    return List.generate(maps.length, (i) => TransactionModel.fromJson(maps[i]));
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      transaction.toJson(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // Debt person methods
  Future<void> insertDebtPerson(DebtPerson person) async {
    final db = await database;
    await db.transaction((txn) async {
      // Insert person
      await txn.insert(
        'debt_people',
        {
          'id': person.id,
          'name': person.name,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Insert transactions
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
    });
  }

  Future<List<DebtPerson>> getDebtPeople() async {
    final db = await database;
    final List<Map<String, dynamic>> peopleMaps = await db.query('debt_people');
    
    return Future.wait(peopleMaps.map((personMap) async {
      final List<Map<String, dynamic>> transactionMaps = await db.query(
        'debt_transactions',
        where: 'person_id = ?',
        whereArgs: [personMap['id']],
      );

      final transactions = transactionMaps.map((txMap) {
        final Map<String, dynamic> txJson = Map<String, dynamic>.from(txMap);
        txJson.remove('person_id'); // Remove the foreign key before creating the object
        return DebtTransaction.fromJson(txJson);
      }).toList();

      return DebtPerson(
        id: personMap['id'],
        name: personMap['name'],
        transactions: transactions,
      );
    }));
  }

  Future<void> deleteDebtPerson(String id) async {
    final db = await database;
    await db.delete(
      'debt_people',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateDebtPerson(DebtPerson person) async {
    final db = await database;
    await db.transaction((txn) async {
      // Update person
      await txn.update(
        'debt_people',
        {
          'name': person.name,
        },
        where: 'id = ?',
        whereArgs: [person.id],
      );

      // Delete existing transactions
      await txn.delete(
        'debt_transactions',
        where: 'person_id = ?',
        whereArgs: [person.id],
      );

      // Insert new transactions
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
    });
  }

  // Debt transaction methods
  Future<void> addDebtTransaction(String personId, DebtTransaction transaction) async {
    final db = await database;
    await db.insert(
      'debt_transactions',
      {
        ...transaction.toJson(),
        'person_id': personId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Utility methods
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('debt_people');
      await txn.delete('debt_transactions');
    });
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
} 