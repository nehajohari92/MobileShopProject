// lib/Database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  final supabase = Supabase.instance.client;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('customers.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        // ✅ Ensure tables exist
        await db.execute('''
          CREATE TABLE IF NOT EXISTS customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            mobile TEXT NOT NULL,
            location TEXT NOT NULL,
            shop TEXT NOT NULL,
            synced INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS batteries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            brand TEXT,
            capacity TEXT,
            price REAL,
            phone_models TEXT,
            mah TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS folders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            brand TEXT NOT NULL,
            model TEXT NOT NULL,
            price REAL,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobile TEXT NOT NULL,
        location TEXT NOT NULL,
        shop TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE batteries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        brand TEXT,
        capacity TEXT,
        price REAL,
        phone_models TEXT,
        mah TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        price REAL,
        synced INTEGER DEFAULT 0
      )
    ''');
  }

  // ------------------ Customers CRUD ------------------
  Future<int> insertCustomer(Map<String, dynamic> row) async {
    final db = await database;
    row['synced'] = 0; // mark unsynced
    return await db.insert('customers', row,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getCustomers() async {
    final db = await database;
    return await db.query('customers', orderBy: 'id DESC');
  }

  // ------------------ Batteries CRUD ------------------
  Future<int> insertBattery(Map<String, dynamic> row) async {
    final db = await database;
    row['synced'] = 0;
    return await db.insert('batteries', row,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getBatteries() async {
    final db = await database;
    return await db.query('batteries', orderBy: 'id DESC');
  }

  // ------------------ Battery helpers ------------------
  Future<List<Map<String, dynamic>>> getBatteryByName(String name) async {
    final db = await database;
    return await db.query(
      'batteries',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future<int> updateBattery(int id, Map<String, dynamic> row) async {
    final db = await database;
    row['synced'] = 0; // mark as unsynced again (needs to re-sync)
    return await db.update(
      'batteries',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBattery(int id) async {
    final db = await database;
    return await db.delete(
      'batteries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ------------------ Folders CRUD ------------------
  Future<int> insertFolder(Map<String, dynamic> row) async {
    final db = await database;
    row['synced'] = 0;
    return await db.insert('folders', row,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getFolders() async {
    final db = await database;
    return await db.query('folders', orderBy: 'id DESC');
  }

  // ========================= Folder Methods =============================

// Get folder by ID
Future<Map<String, dynamic>?> getFolderById(int id) async {
  final db = await database;
  final res = await db.query(
    'folders',
    where: 'id = ?',
    whereArgs: [id],
  );
  if (res.isNotEmpty) {
    return res.first;
  }
  return null;
}

// Update folder
Future<int> updateFolder(int id, Map<String, dynamic> folder) async {
  final db = await database;
  return await db.update(
    'folders',
    folder,
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Delete folder
Future<int> deleteFolder(int id) async {
  final db = await database;
  return await db.delete(
    'folders',
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Delete all folders (optional utility method)
Future<int> deleteAllFolders() async {
  final db = await database;
  return await db.delete('folders');
}


// Search folders by name
Future<List<Map<String, dynamic>>> searchFolders(String keyword) async {
  final db = await database;
  return await db.query(
    'folders',
    where: 'name LIKE ?',
    whereArgs: ['%$keyword%'],
    orderBy: "id DESC",
  );
}


  // ------------------ Sync Helpers ------------------
  Future<void> _syncTable(String tableName) async {
    final db = await database;
    final unsynced =
        await db.query(tableName, where: 'synced = ?', whereArgs: [0]);

    for (var row in unsynced) {
      try {
        final response = await supabase.from(tableName).upsert(row).select();
        if (response.isNotEmpty) {
          await db.update(
            tableName,
            {'synced': 1},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      } catch (e) {
        // You may want to log or handle Supabase errors
        print("❌ Sync error on $tableName: $e");
      }
    }
  }

  /// 🔹 Sync All Local Tables → Supabase
  Future<void> syncAll() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) return;

    await _syncTable('customers');
    await _syncTable('batteries');
    await _syncTable('folders');
  }

   // ─────────────── SYNC HELPERS ───────────────

  /// Get all folders where isSynced = 0 (need syncing to Supabase)
  Future<List<Map<String, dynamic>>> getUnsyncedFolders() async {
    final db = await instance.database;
    return await db.query('folders', where: 'isSynced = ?', whereArgs: [0]);
  }

  /// Mark folder as synced after successful Supabase insert/update
  Future<int> markFolderAsSynced(int id) async {
    final db = await instance.database;
    return await db.update(
      'folders',
      {'isSynced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Insert new OR update existing folder (used when pulling from Supabase)
  Future<void> insertOrUpdateFolder(Map<String, dynamic> folder) async {
    final db = await instance.database;

    final existing = await db.query(
      'folders',
      where: 'id = ?',
      whereArgs: [folder['id']],
    );

    if (existing.isEmpty) {
      folder['isSynced'] = 1; // mark synced since it came from server
      await db.insert('folders', folder);
    } else {
      folder['isSynced'] = 1;
      await db.update(
        'folders',
        folder,
        where: 'id = ?',
        whereArgs: [folder['id']],
      );
    }
  }

  // In database_helper.dart
Future<Map<String, dynamic>> getAllLocalData() async {
  final db = await database;

  final customers = await db.query('customers');
  final batteries = await db.query('batteries');
  final folders = await db.query('folders');

  return {
    'customers': customers,
    'batteries': batteries,
    'folders': folders,
  };
}

}
