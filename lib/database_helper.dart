import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'note_model.dart';

  class DatabaseHelper {
    static DatabaseHelper? _instance;
    static Database? _database;

    // Table column names
    static const String tableName = 'notas';
    static const String columnId = 'id';
    static const String columnTitle = 'titulo';
    static const String columnContent = 'contenido';
    static const String columnDate = 'fecha'; // Almacenado como número (timestamp)
    static const String columnImportant = 'importante'; // Guardado como 0 o 1

    // Private constructor
    DatabaseHelper._internal();

    factory DatabaseHelper() {
      _instance ??= DatabaseHelper._internal();
      return _instance!;
    }

    Future<Database> get database async {
      if (_database != null) return _database!;
      _database = await _initDatabase();
      return _database!;
    }

    Future<Database> _initDatabase() async {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final dbPath = path.join(documentsDirectory.path, 'notes.db');

      return await openDatabase(
        dbPath,
        version: 1,
        onCreate: _onCreate,
      );
    }

    Future _onCreate(Database db, int version) async {
      await db.execute('''
        CREATE TABLE $tableName (
          $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
          $columnTitle TEXT NOT NULL,
          $columnContent TEXT,
          $columnDate INTEGER NOT NULL,
          $columnImportant INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }

    // CREATE: Insert a new note
    Future<int> insertNote(Note note) async {
      final db = await database;
      return await db.insert(tableName, note.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // READ: Get all notes
    Future<List<Map<String, dynamic>>> getAllNotes() async {
      final db = await database;
      return await db.query(tableName, orderBy: '$columnId DESC');
    }

    // READ: Get note by id
    Future<List<Map<String, dynamic>>> getNoteById(int id) async {
      final db = await database;
      return await db.query(
        tableName,
        where: '$columnId = ?',
        whereArgs: [id],
      );
    }

    // UPDATE: Update an existing note
    Future<int> updateNote(Note note) async {
      final db = await database;
      return await db.update(
        tableName,
        note.toMap(),
        where: '$columnId = ?',
        whereArgs: [note.id],
      );
    }

    // DELETE: Delete a note
    Future<int> deleteNote(int id) async {
      final db = await database;
      return await db.delete(
        tableName,
        where: '$columnId = ?',
        whereArgs: [id],
      );
    }

    // Search notes with LIKE
    Future<List<Map<String, dynamic>>> searchNotes(String query) async {
      final db = await database;
      return await db.query(
        tableName,
        where: '$columnTitle LIKE ?',
        whereArgs: ['%$query%'],
      );
    }
  }
