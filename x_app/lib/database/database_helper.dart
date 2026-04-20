import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/user.dart';
import '../models/account.dart';
import '../models/payment.dart';
import '../models/complaint.dart';
import '../models/saved_card.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal() {
    if (databaseFactory == null) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'iks_fokino.db');
    print('Путь к базе данных: $path');
    return await openDatabase(
      path,
      version: 3, 
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        account_number TEXT,
        type TEXT,
        balance REAL,
        consumption REAL,
        last_reading REAL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        account_id INTEGER,
        amount REAL,
        date TEXT,
        bank TEXT,
        FOREIGN KEY (account_id) REFERENCES accounts (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE complaints(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        title TEXT,
        description TEXT,
        type TEXT,
        status TEXT,
        date TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE saved_cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        bank_name TEXT,
        card_number TEXT,
        expiry TEXT,
        cvv TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS saved_cards(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          bank_name TEXT,
          card_number TEXT,
          expiry TEXT,
          cvv TEXT,
          FOREIGN KEY (user_id) REFERENCES users (id)
        )
      ''');
    }
    if (oldVersion < 3) {
    await db.execute('ALTER TABLE complaints ADD COLUMN type TEXT');
    }
  }

  // User methods
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  // Account methods
  Future<int> insertAccount(Account account) async {
    final db = await database;
    return await db.insert('accounts', account.toMap());
  }

  Future<List<Account>> getAccountsForUser(int userId) async {
    final db = await database;
    final maps = await db.query('accounts', where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Account.fromMap(maps[i]));
  }

  Future<void> updateAccount(Account account) async {
    final db = await database;
    await db.update('accounts', account.toMap(), where: 'id = ?', whereArgs: [account.id]);
  }

  // Payment methods
  Future<int> insertPayment(Payment payment) async {
    final db = await database;
    return await db.insert('payments', payment.toMap());
  }

  Future<List<Payment>> getPaymentsForAccount(int accountId) async {
    final db = await database;
    final maps = await db.query('payments', where: 'account_id = ?', whereArgs: [accountId]);
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  // Complaint methods
  Future<int> insertComplaint(Complaint complaint) async {
    final db = await database;
    return await db.insert('complaints', complaint.toMap());
  }

  Future<List<Complaint>> getComplaintsForUser(int userId) async {
    final db = await database;
    final maps = await db.query('complaints', where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Complaint.fromMap(maps[i]));
  }

  Future<int> insertSavedCard(SavedCard card) async {
  final db = await database;
  return await db.insert('saved_cards', card.toMap());
}

Future<SavedCard?> getSavedCard(int userId, String bankName) async {
  final db = await database;
  final maps = await db.query(
    'saved_cards',
    where: 'user_id = ? AND bank_name = ?',
    whereArgs: [userId, bankName],
  );
  if (maps.isEmpty) return null;
  return SavedCard.fromMap(maps.first);
}

Future<void> updateSavedCard(SavedCard card) async {
  final db = await database;
  await db.update(
    'saved_cards',
    card.toMap(),
    where: 'id = ?',
    whereArgs: [card.id],
  );
}
}