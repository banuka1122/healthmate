import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/health_record.dart';

class DatabaseHelper {
  // Singleton pattern - only one instance of database
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('health_records.db');
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Create table
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE health_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');

    // Insert dummy data for testing
    await _insertDummyData(db);
  }

  // Insert dummy data
  Future _insertDummyData(Database db) async {
    final dummyRecords = [
      {'date': '2025-11-25', 'steps': 8000, 'calories': 2000, 'water': 2000},
      {'date': '2025-11-26', 'steps': 10000, 'calories': 2200, 'water': 2500},
      {'date': '2025-11-27', 'steps': 6000, 'calories': 1800, 'water': 1500},
    ];

    for (var record in dummyRecords) {
      await db.insert('health_records', record);
    }
  }

  // CREATE - Insert a new record
  Future<int> insertRecord(HealthRecord record) async {
    final db = await database;
    return await db.insert('health_records', record.toMap());
  }

  // READ - Get all records
  Future<List<HealthRecord>> getAllRecords() async {
    final db = await database;
    final result = await db.query('health_records', orderBy: 'date DESC');

    return result.map((map) => HealthRecord.fromMap(map)).toList();
  }

  // READ - Get record by ID
  Future<HealthRecord?> getRecordById(int id) async {
    final db = await database;
    final result = await db.query(
      'health_records',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return HealthRecord.fromMap(result.first);
    }
    return null;
  }

  // READ - Get records by date
  Future<List<HealthRecord>> getRecordsByDate(String date) async {
    final db = await database;
    final result = await db.query(
      'health_records',
      where: 'date = ?',
      whereArgs: [date],
    );

    return result.map((map) => HealthRecord.fromMap(map)).toList();
  }

  // UPDATE - Update existing record
  Future<int> updateRecord(HealthRecord record) async {
    final db = await database;
    return await db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // DELETE - Delete a record
  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
  }

  // Close database
  Future close() async {
    final db = _database;
    db?.close();
  }
}
