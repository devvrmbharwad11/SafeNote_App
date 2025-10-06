import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../Data/Model/NoteModel.dart';

class DatabaseService extends GetxService {
  late Database _db;

  Future<DatabaseService> init() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'easysafe.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE preferences (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            title TEXT,
            folder TEXT,
            encryptedContent TEXT,
            lastModified TEXT,
            imagePath TEXT
          )
        ''');
      },
    );
    return this;
  }

  Future<void> setPreference(String key, String value) async {
    await _db.insert('preferences', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getPreference(String key) async {
    final result = await _db.query(
      'preferences',
      where: 'key = ?',
      whereArgs: [key],
    );
    return result.isNotEmpty ? result.first['value'] as String? : null;
  }

  Future<void> saveNote(Note note) async {
    await _db.insert(
      'notes',
      note.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Note>> getNotes() async {
    final result = await _db.query('notes');
    return result.map((map) => Note.fromJson(map)).toList();
  }

  Future<void> deleteNote(String id) async {
    await _db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}