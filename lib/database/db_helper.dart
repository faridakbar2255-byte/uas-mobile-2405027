import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kuliner_nusantara.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kuliner (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            kategori TEXT NOT NULL,
            harga INTEGER NOT NULL,
            deskripsi TEXT NOT NULL
          )
        ''');

        await db.insert('kuliner', {
          'nama': 'Gulai Ikan Patin',
          'kategori': 'Makanan Berat',
          'harga': 35000,
          'deskripsi': 'Masakan khas Riau dengan kuah santan dan ikan patin.',
        });

        await db.insert('kuliner', {
          'nama': 'Bolu Kemojo',
          'kategori': 'Kue Tradisional',
          'harga': 25000,
          'deskripsi': 'Kue tradisional khas Melayu Riau.',
        });

        await db.insert('kuliner', {
          'nama': 'Roti Jala',
          'kategori': 'Makanan Ringan',
          'harga': 15000,
          'deskripsi': 'Kuliner tradisional berbentuk jala.',
        });
      },
    );
  }

  static Future<List<Map<String, dynamic>>> getAllKuliner() async {
    final db = await database;
    return await db.query('kuliner', orderBy: 'id DESC');
  }

  static Future<int> tambahKuliner(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('kuliner', data);
  }

  static Future<int> updateKuliner(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('kuliner', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> hapusKuliner(int id) async {
    final db = await database;
    return await db.delete('kuliner', where: 'id = ?', whereArgs: [id]
    );
  }
}
