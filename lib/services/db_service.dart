import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'bettawareness.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE clicks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            button INTEGER NOT NULL,
            timestamp TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertClick(int button) async {
    final db = _db!;
    final now = DateTime.now().toIso8601String();
    return await db.insert('clicks', {'button': button, 'timestamp': now});
  }

  Future<List<Map<String, dynamic>>> getAllClicks() async {
    final db = _db!;
    return await db.query('clicks', orderBy: 'timestamp ASC');
  }

  Future<void> deleteAllClicks() async {
    final db = _db!;
    await db.delete('clicks');
  }
}
