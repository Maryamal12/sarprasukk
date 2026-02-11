import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sarpras.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS admin');
        await db.execute('DROP TABLE IF EXISTS pengaduan');
        await _createDB(db, newVersion);
      },
      onOpen: (db) async {
        // Extra safety check - add missing columns
        try {
          final info = await db.rawQuery('PRAGMA table_info(pengaduan)');
          Set<String> existingColumns = {};
          for (final row in info) {
            existingColumns.add(row['name'].toString());
          }

          if (!existingColumns.contains('tanggal')) {
            await db.execute('ALTER TABLE pengaduan ADD COLUMN tanggal TEXT');
          }
        } catch (e) {
          debugPrint('DatabaseHelper onOpen error: $e');
        }
      },
    );
  }

  Future _createDB(Database db, int version) async {
    // TABEL ADMIN
    await db.execute('''
      CREATE TABLE admin (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // TABEL PENGADUAN
    await db.execute('''
      CREATE TABLE pengaduan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode TEXT UNIQUE,
        nis TEXT,
        kategori TEXT,
        ruang TEXT,
        kelas TEXT,
        deskripsi TEXT,
        status TEXT,
        tanggapan TEXT,
        created_at TEXT
      )
    ''');

    // ADMIN DEFAULT
    await db.insert('admin', {'username': 'admin', 'password': 'admin123'});
  }

  // ================= LOGIN =================
  Future<Map<String, dynamic>?> login(String username, String password) async {
    final db = await instance.database;

    final result = await db.query(
      'admin',
      where: 'username=? AND password=?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // ================= INSERT PENGADUAN =================
  Future<int> insertPengaduan(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('pengaduan', data);
  }

  // ================= GET BY STATUS =================
  Future<List<Map<String, dynamic>>> getPengaduanByStatus(String status) async {
    final db = await instance.database;
    return await db.query(
      'pengaduan',
      where: 'status=?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
  }

  // ================= UPDATE STATUS =================
  Future<int> updateStatus(String kode, String status) async {
    final db = await instance.database;
    return await db.update(
      'pengaduan',
      {'status': status},
      where: 'kode=?',
      whereArgs: [kode],
    );
  }

  // ================= GET BY KODE =================
  Future<Map<String, dynamic>?> getPengaduanByKode(String kode) async {
    final db = await instance.database;
    final result = await db.query(
      'pengaduan',
      where: 'kode=?',
      whereArgs: [kode],
      limit: 1,
    );

    if (result.isNotEmpty) return result.first;
    return null;
  }
}
