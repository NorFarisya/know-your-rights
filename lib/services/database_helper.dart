
// Import SQLite package for local database operations.
import 'package:sqflite/sqflite.dart';

// Import path package to construct the database file path.
import 'package:path/path.dart';

// Import model classes for database mapping.
import '../models/personal_note.dart';
import '../models/rights_category.dart';

// ======================================================
// KNOW YOUR RIGHTS - DATABASE HELPER
// ======================================================
// This class manages the local SQLite database.
//
// It creates the database, defines the related tables
// and manages all CRUD operations for the application.
//
// A singleton pattern ensures that the application
// uses one shared DatabaseHelper instance.

class DatabaseHelper {
  // ----------------------------------------------------
  // 1. SINGLETON INSTANCE
  // ----------------------------------------------------

  // Private constructor prevents unnecessary instances.
  DatabaseHelper._();

  // Shared DatabaseHelper instance.
  static final DatabaseHelper instance = DatabaseHelper._();

  // ----------------------------------------------------
  // 2. DATABASE CONFIGURATION
  // ----------------------------------------------------

  static const String _databaseName = 'know_your_rights.db';

  static const int _databaseVersion = 1;

  // Stores the database initialization Future.
  Future<Database>? _database;

  // ----------------------------------------------------
  // 3. GET DATABASE
  // ----------------------------------------------------

  // Opens the database if it has not been initialized.
  // Otherwise, returns the existing database connection.

  Future<Database> get database {
    return _database ??= _initializeDatabase();
  }

  // ----------------------------------------------------
  // 4. INITIALIZE DATABASE
  // ----------------------------------------------------

  Future<Database> _initializeDatabase() async {
    // Retrieve the database directory on the device.
    final databaseDirectory = await getDatabasesPath();

    // Construct the complete database file path.
    final databasePath = join(
      databaseDirectory,
      _databaseName,
    );

    // Open the existing database or create a new one.
    return await openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: _configureDatabase,
      onCreate: _createDatabase,
    );
  }

  // ----------------------------------------------------
  // 5. ENABLE FOREIGN KEY SUPPORT
  // ----------------------------------------------------

  // Ensures that every personal note references
  // a valid category in the categories table.

  Future<void> _configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // ----------------------------------------------------
  // 6. CREATE DATABASE TABLES
  // ----------------------------------------------------

  // Runs when the database is created for the first time.

  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    // TABLE 1: CATEGORIES

    await db.execute('''
      CREATE TABLE categories (
        category_id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // TABLE 2: PERSONAL NOTES
    // category_id references the categories table,
    // establishing a one-to-many relationship.

    await db.execute('''
      CREATE TABLE personal_notes (
        note_id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        is_example INTEGER NOT NULL DEFAULT 0
          CHECK (is_example IN (0, 1)),
        FOREIGN KEY (category_id)
          REFERENCES categories(category_id)
      )
    ''');

    // Insert the default rights categories.
    await _insertDefaultCategories(db);
  }

  // ----------------------------------------------------
  // 7. INSERT DEFAULT CATEGORIES
  // ----------------------------------------------------

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = [
      'Employment',
      'Consumer',
      'Digital',
      'Housing',
    ];

    for (final category in categories) {
      await db.insert(
        'categories',
        {'name': category},
      );
    }
  }

  // ----------------------------------------------------
  // 8. RETRIEVE RIGHTS CATEGORIES
  // ----------------------------------------------------

  // Retrieves all available categories from SQLite.
  // Each record is converted into a RightsCategory object.

  Future<List<RightsCategory>> getCategories() async {
    final db = await database;

    final List<Map<String, dynamic>> records =
        await db.query(
      'categories',
      orderBy: 'category_id ASC',
    );

    return records
        .map((record) => RightsCategory.fromMap(record))
        .toList();
  }

  // ----------------------------------------------------
  // 9. CREATE - INSERT A NEW PERSONAL NOTE
  // ----------------------------------------------------

  // Inserts a new note into the personal_notes table.
  // SQLite automatically assigns a unique note ID.

  Future<int> insertNote(PersonalNote note) async {
    final db = await database;

    // Every saved note must reference a category.
    if (note.categoryId == null) {
      throw ArgumentError('A valid category is required.');
    }

    // Convert the Dart object into database values.
    final values = note.toMap();

    // Allow SQLite to generate the new primary key.
    values.remove('note_id');

    // Insert the note and return its generated ID.
    return await db.insert(
      'personal_notes',
      values,
    );
  }

  // ----------------------------------------------------
  // 10. READ - RETRIEVE ALL PERSONAL NOTES
  // ----------------------------------------------------

  // Retrieves saved notes together with their category names.
  //
  // INNER JOIN connects personal_notes and categories
  // using their shared category_id.

  Future<List<PersonalNote>> getNotes() async {
    final db = await database;

    final List<Map<String, dynamic>> records =
        await db.rawQuery('''
      SELECT
        personal_notes.note_id,
        personal_notes.title,
        personal_notes.description,
        personal_notes.category_id,
        personal_notes.is_example,
        categories.name AS category_name
      FROM personal_notes
      INNER JOIN categories
        ON personal_notes.category_id = categories.category_id
      ORDER BY personal_notes.note_id DESC
    ''');

    // Convert each database record into a PersonalNote.
    return records
        .map((record) => PersonalNote.fromMap(record))
        .toList();
  }

  // ----------------------------------------------------
  // 11. UPDATE - EDIT AN EXISTING PERSONAL NOTE
  // ----------------------------------------------------

  // Updates a note using its unique database ID.
  // Parameterised queries identify the correct record.

  Future<int> updateNote(PersonalNote note) async {
    final db = await database;

    // An existing note must have a database ID.
    if (note.id == null) {
      throw ArgumentError('Note ID is required for updating.');
    }

    // Every saved note must reference a category.
    if (note.categoryId == null) {
      throw ArgumentError('A valid category is required.');
    }

    final values = note.toMap();

    // The primary key should not be modified.
    values.remove('note_id');

    // Update only the selected note.
    return await db.update(
      'personal_notes',
      values,
      where: 'note_id = ?',
      whereArgs: [note.id],
    );
  }

  // ----------------------------------------------------
  // 12. DELETE - REMOVE A PERSONAL NOTE
  // ----------------------------------------------------

  // Permanently removes a selected note from SQLite
  // using its unique database ID.

  Future<int> deleteNote(int id) async {
    final db = await database;

    return await db.delete(
      'personal_notes',
      where: 'note_id = ?',
      whereArgs: [id],
    );
  }

  // ----------------------------------------------------
  // 13. DATABASE CONNECTION TEST
  // ----------------------------------------------------

  Future<void> testDatabaseConnection() async {
    final db = await database;

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );

    final categories = await db.query('categories');

    final notes = await db.query('personal_notes');

    final foreignKeys = await db.rawQuery(
      'PRAGMA foreign_keys',
    );

    print('DATABASE INITIALIZED SUCCESSFULLY');
    print('Database path: ${db.path}');
    print('Database tables: $tables');
    print('Available categories: $categories');
    print('Personal notes: ${notes.length} record(s)');
    print('Foreign key status: $foreignKeys');
  }

  // ----------------------------------------------------
  // 14. TEMPORARY CRUD TEST
  // ----------------------------------------------------

  // Tests all four database operations before connecting
  // them to the application interface.
  //
  // The temporary test note is removed after testing.

  Future<void> testCRUDOperations() async {
    int? testNoteId;

    try {
      print('========== CRUD TEST STARTED ==========');

      // Retrieve available categories from SQLite.
      final categories = await getCategories();

      final category = categories.firstWhere(
        (item) => item.name == 'Employment',
      );

      // CREATE
      final newNote = PersonalNote(
        title: 'SQLite Test Note',
        category: category.name,
        categoryId: category.id,
        description: 'Testing local database storage.',
      );

      final insertedId = await insertNote(newNote);
      testNoteId = insertedId;

      print('CREATE SUCCESS: Note ID = $insertedId');

      // READ
      final savedNotes = await getNotes();

      final savedNote = savedNotes.firstWhere(
        (note) => note.id == insertedId,
      );

      if (savedNote.title != newNote.title ||
          savedNote.description != newNote.description ||
          savedNote.categoryId != newNote.categoryId ||
          savedNote.category != newNote.category) {
        throw StateError('Saved note does not match.');
      }

      print('READ SUCCESS: ${savedNote.title}');
      print('Category: ${savedNote.category}');
      print('Description: ${savedNote.description}');

      // UPDATE
      final updatedNote = PersonalNote(
        id: insertedId,
        title: 'Updated SQLite Test Note',
        category: category.name,
        categoryId: category.id,
        description: 'Database update successful.',
      );

      final updatedRows = await updateNote(updatedNote);

      final notesAfterUpdate = await getNotes();

      final verifiedNote = notesAfterUpdate.firstWhere(
        (note) => note.id == insertedId,
      );

      if (updatedRows != 1 ||
          verifiedNote.title != updatedNote.title ||
          verifiedNote.description != updatedNote.description) {
        throw StateError('Note update verification failed.');
      }

      print('UPDATE SUCCESS: $updatedRows row updated');
      print('Updated title: ${verifiedNote.title}');

      // DELETE
      final deletedRows = await deleteNote(insertedId);

      final remainingNotes = await getNotes();

      final noteStillExists = remainingNotes.any(
        (note) => note.id == insertedId,
      );

      if (deletedRows != 1 || noteStillExists) {
        throw StateError('Note deletion verification failed.');
      }

      // The temporary test record has been removed.
      testNoteId = null;

      print('DELETE SUCCESS: $deletedRows row deleted');
      print('Test note still exists: $noteStillExists');

      print('ALL FOUR CRUD OPERATIONS PASSED');
    } finally {
      // Remove only the temporary test record if a test fails.
      if (testNoteId != null) {
        await deleteNote(testNoteId);
      }
    }
  }
}
