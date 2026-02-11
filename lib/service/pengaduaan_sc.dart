import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class PengaduanService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'sarpras.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pengaduan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kode TEXT,
            nis TEXT,
            kategori TEXT,
            ruang TEXT,
            kelas TEXT,
            deskripsi TEXT,
            status TEXT,
            tanggapan TEXT,
            tanggal TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Migrate from v1/v2 to v3 - add missing columns
        try {
          final info = await db.rawQuery('PRAGMA table_info(pengaduan)');
          Set<String> existingColumns = {};
          for (final row in info) {
            existingColumns.add(row['name'].toString());
          }

          // Add tanggal column if missing
          if (!existingColumns.contains('tanggal')) {
            await db.execute('ALTER TABLE pengaduan ADD COLUMN tanggal TEXT');
            debugPrint('Added tanggal column to pengaduan table');
          }

          // Add tanggapan column if missing
          if (!existingColumns.contains('tanggapan')) {
            await db.execute('ALTER TABLE pengaduan ADD COLUMN tanggapan TEXT');
            debugPrint('Added tanggapan column to pengaduan table');
          }
        } catch (e) {
          debugPrint('Migration error: $e');
        }
      },
      onOpen: (db) async {
        // Extra safety check on every open
        try {
          final info = await db.rawQuery('PRAGMA table_info(pengaduan)');
          Set<String> existingColumns = {};
          for (final row in info) {
            existingColumns.add(row['name'].toString());
          }

          if (!existingColumns.contains('tanggal')) {
            await db.execute('ALTER TABLE pengaduan ADD COLUMN tanggal TEXT');
            debugPrint('Added tanggal column in onOpen');
          }

          if (!existingColumns.contains('tanggapan')) {
            await db.execute('ALTER TABLE pengaduan ADD COLUMN tanggapan TEXT');
            debugPrint('Added tanggapan column in onOpen');
          }
        } catch (e) {
          debugPrint('onOpen error: $e');
        }
      },
    );
  }

  // ================= INSERT =================
  Future<int> insertPengaduan(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('pengaduan', data);
  }

  // ================= GET SELESAI =================
  Future<List<Map<String, dynamic>>> getPengaduanSelesai() async {
    final db = await database;
    return await db.query(
      'pengaduan',
      where: 'status = ?',
      whereArgs: ['selesai'],
      orderBy: 'id DESC',
    );
  }

  Future<Map<String, dynamic>?> getByKode(String kode) async {
    final db = await database;

    final result = await db.query(
      'pengaduan',
      where: 'kode = ?',
      whereArgs: [kode],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    } else {
      return null;
    }
  }

  // ================= UPDATE STATUS =================
  Future<int> updateStatus(String kode, String status) async {
    final db = await database;
    return await db.update(
      'pengaduan',
      {'status': status},
      where: 'kode = ?',
      whereArgs: [kode],
    );
  }

  // Update both status and tanggapan (pendapat) together
  Future<int> updateStatusAndTanggapan(
    String kode,
    String status,
    String? tanggapan,
  ) async {
    final db = await database;
    return await db.update(
      'pengaduan',
      {'status': status, 'tanggapan': tanggapan},
      where: 'kode = ?',
      whereArgs: [kode],
    );
  }

  Future<List<Map<String, dynamic>>> getByStatus(String status) async {
    final db = await database;
    return await db.query(
      'pengaduan',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'id DESC',
    );
  }

  // Get all pengaduan
  Future<List<Map<String, dynamic>>> getAllPengaduan() async {
    final db = await database;
    return await db.query('pengaduan', orderBy: 'id DESC');
  }
}
