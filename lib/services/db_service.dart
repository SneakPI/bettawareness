import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'project_service.dart';

class DatabaseService {
  Future<void> updateEntry(int id, String date, String time, int button) async {
    final db = _db!;
    await db.update(
      'logs',
      {'date': date, 'time': time, 'button': button},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteEntry(int id) async {
    final db = _db!;
    await db.delete('logs', where: 'id = ?', whereArgs: [id]);
  }

  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  Database? _db;
  final _projectService = ProjectService();

  Future<void> init() async {
    if (_db != null) return;
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'bettawareness.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            project TEXT NOT NULL,
            date TEXT NOT NULL,
            time TEXT NOT NULL,
            button INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add project column to existing logs table
          await db.execute(
            'ALTER TABLE logs ADD COLUMN project TEXT DEFAULT "Bettawareness"',
          );
        }
      },
    );

    // Ensure we have the project column for existing databases
    final columns = await _db!.rawQuery('PRAGMA table_info(logs)');
    final hasProjectColumn = columns.any((col) => col['name'] == 'project');

    if (!hasProjectColumn) {
      await _db!.execute(
        'ALTER TABLE logs ADD COLUMN project TEXT DEFAULT "Bettawareness"',
      );
    }
  }

  Future<int> insertClick(int button) async {
    final db = _db!;
    final now = DateTime.now();
    final data = {
      'project': _projectService.currentProject,
      'date':
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      'time':
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      'button': button,
    };
    return await db.insert('logs', data);
  }

  Future<List<Map<String, dynamic>>> getAllClicks() async {
    final db = _db!;
    return await db.query(
      'logs',
      where: 'project = ?',
      whereArgs: [_projectService.currentProject],
      orderBy: 'id ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getClicksForProject(
    String projectName,
  ) async {
    final db = _db!;
    return await db.query(
      'logs',
      where: 'project = ?',
      whereArgs: [projectName],
      orderBy: 'id ASC',
    );
  }

  Future<void> deleteAllClicks() async {
    final db = _db!;
    await db.delete(
      'logs',
      where: 'project = ?',
      whereArgs: [_projectService.currentProject],
    );
  }

  Future<List<Map<String, dynamic>>> getLogs() async {
    final db = _db!;
    return await db.query(
      'logs',
      where: 'project = ?',
      whereArgs: [_projectService.currentProject],
      orderBy: 'id ASC',
    );
  }
}
