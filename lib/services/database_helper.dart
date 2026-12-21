import 'package:flutter/foundation.dart';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/app_user.dart';
import '../models/personal_note.dart';
import '../models/rights_category.dart';

// ======================================================
// KNOW YOUR RIGHTS - DATABASE HELPER
// ======================================================

class DatabaseHelper {
  // ----------------------------------------------------
  // 1. SINGLETON INSTANCE
  // ----------------------------------------------------

  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  // ----------------------------------------------------
  // 2. DATABASE CONFIGURATION
  // ----------------------------------------------------

  // Uses a separate SQLite database during backend testing.
  // The normal application database remains unchanged.

  static const String _databaseName =
      bool.fromEnvironment('KYR_BACKEND_TEST')
          ? 'know_your_rights_backend_test.db'
          : 'know_your_rights.db';

  // Version 2 introduces user authentication and ownership.
  static const int _databaseVersion = 2;

  Future<Database>? _database;

  // ----------------------------------------------------
  // 3. GET DATABASE
  // ----------------------------------------------------

  Future<Database> get database {
    return _database ??= _initializeDatabase();
  }

  // ----------------------------------------------------
  // 4. INITIALIZE DATABASE
  // ----------------------------------------------------

  Future<Database> _initializeDatabase() async {
    final databaseDirectory = await getDatabasesPath();

    final databasePath = join(databaseDirectory, _databaseName);

    return await openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: _configureDatabase,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  // ----------------------------------------------------
  // 5. ENABLE FOREIGN KEY SUPPORT
  // ----------------------------------------------------

  Future<void> _configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // ----------------------------------------------------
  // 6. CREATE DATABASE TABLES
  // ----------------------------------------------------

  Future<void> _createDatabase(Database db, int version) async {
    // TABLE 1: CATEGORIES

    await db.execute('''
      CREATE TABLE categories (
        category_id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // TABLE 2: USERS

    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // TABLE 3: PERSONAL NOTES

    await db.execute('''
      CREATE TABLE personal_notes (
        note_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        is_example INTEGER NOT NULL DEFAULT 0
          CHECK (is_example IN (0, 1)),

        FOREIGN KEY (user_id)
          REFERENCES users(user_id)
          ON DELETE CASCADE,

        FOREIGN KEY (category_id)
          REFERENCES categories(category_id)
      )
    ''');

    // Index improves retrieval of notes by user ID.

    await db.execute('''
      CREATE INDEX idx_personal_notes_user_id
      ON personal_notes(user_id)
    ''');

    // Insert the default rights categories.

    await _insertDefaultCategories(db);
  }

  // ----------------------------------------------------
  // 7. DATABASE VERSION MIGRATION
  // ----------------------------------------------------

  // Upgrades existing version 1 databases to version 2.
  //
  // Existing categories and personal notes are preserved.
  // Existing notes receive NULL user_id because they
  // were created before user registration was introduced.

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Create the new users table.

      await db.execute('''
        CREATE TABLE users (
          user_id INTEGER PRIMARY KEY AUTOINCREMENT,
          full_name TEXT NOT NULL,
          email TEXT NOT NULL COLLATE NOCASE UNIQUE,
          password_hash TEXT NOT NULL,
          password_salt TEXT NOT NULL,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Add user ownership to the existing notes table.

      await db.execute('''
        ALTER TABLE personal_notes
        ADD COLUMN user_id INTEGER
        REFERENCES users(user_id)
        ON DELETE CASCADE
      ''');

      // Create an index for user-specific note retrieval.

      await db.execute('''
        CREATE INDEX idx_personal_notes_user_id
        ON personal_notes(user_id)
      ''');
    }
  }

  // ----------------------------------------------------
  // 8. INSERT DEFAULT CATEGORIES
  // ----------------------------------------------------

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = ['Employment', 'Consumer', 'Digital', 'Housing'];

    for (final category in categories) {
      await db.insert('categories', {'name': category});
    }
  }

  // ----------------------------------------------------
  // 9. USER AUTHENTICATION DATABASE OPERATIONS
  // ----------------------------------------------------

  // Registers a new user in the SQLite database.
  // The password hash and salt are generated by AuthService.

  Future<int> insertUser(
    AppUser user, {
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final db = await database;

    final values = user.toMap();

    // Allow SQLite to generate the user's primary key.
    values.remove('user_id');

    // Add the protected password information.
    values['password_hash'] = passwordHash;
    values['password_salt'] = passwordSalt;

    return await db.insert(
      'users',
      values,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Retrieves a registered user by email address.
  // Parameterised queries prevent SQL injection.

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;

    final records = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (records.isEmpty) {
      return null;
    }

    return records.first;
  }

  // ----------------------------------------------------
  // 10. RETRIEVE RIGHTS CATEGORIES
  // ----------------------------------------------------

  Future<List<RightsCategory>> getCategories() async {
    final db = await database;

    final records = await db.query('categories', orderBy: 'category_id ASC');

    return records.map((record) => RightsCategory.fromMap(record)).toList();
  }

  // ----------------------------------------------------
  // 11. CREATE - INSERT PERSONAL NOTE
  // ----------------------------------------------------

  // Saves a note belonging to the authenticated user.

  Future<int> insertNote(PersonalNote note, {required int userId}) async {
    final db = await database;

    if (note.categoryId == null) {
      throw ArgumentError('A valid category is required.');
    }

    final values = note.toMap();

    // Allow SQLite to generate the note ID.
    values.remove('note_id');

    // Assign the note to the authenticated user.
    values['user_id'] = userId;

    return await db.insert('personal_notes', values);
  }

  // ----------------------------------------------------
  // 12. READ - RETRIEVE USER'S PERSONAL NOTES
  // ----------------------------------------------------

  // Retrieves only the notes belonging to the
  // authenticated user's account.

  Future<List<PersonalNote>> getNotesForUser(int userId) async {
    final db = await database;

    final records = await db.rawQuery(
      '''
      SELECT
        personal_notes.note_id,
        personal_notes.user_id,
        personal_notes.title,
        personal_notes.description,
        personal_notes.category_id,
        personal_notes.is_example,
        categories.name AS category_name

      FROM personal_notes

      INNER JOIN categories
        ON personal_notes.category_id =
           categories.category_id

      WHERE personal_notes.user_id = ?

      ORDER BY personal_notes.note_id DESC
    ''',
      [userId],
    );

    return records.map((record) => PersonalNote.fromMap(record)).toList();
  }

  // ----------------------------------------------------
  // 13. UPDATE - EDIT PERSONAL NOTE
  // ----------------------------------------------------

  // Updates a note only when it belongs to
  // the authenticated user.

  Future<int> updateNote(PersonalNote note, {required int userId}) async {
    final db = await database;

    if (note.id == null) {
      throw ArgumentError('Note ID is required.');
    }

    if (note.categoryId == null) {
      throw ArgumentError('A valid category is required.');
    }

    final values = note.toMap();

    // Prevent modification of the note ID and owner.
    values.remove('note_id');
    values.remove('user_id');

    return await db.update(
      'personal_notes',
      values,
      where: 'note_id = ? AND user_id = ?',
      whereArgs: [note.id, userId],
    );
  }

  // ----------------------------------------------------
  // 14. DELETE - REMOVE PERSONAL NOTE
  // ----------------------------------------------------

  // A user can only delete notes belonging to their account.

  Future<int> deleteNote(int id, {required int userId}) async {
    final db = await database;

    return await db.delete(
      'personal_notes',
      where: 'note_id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // ----------------------------------------------------
  // 15. DATABASE CONNECTION TEST
  // ----------------------------------------------------

  // Verifies database initialization, database version,
  // available tables and foreign key support.
  //
  // Only record counts are retrieved for diagnostics.

  Future<void> testDatabaseConnection() async {
    final db = await database;

    final tables = await db.rawQuery('''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      ORDER BY name
    ''');

    // Retrieve the number of records in each table.

    final categories = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM categories',
    );

    final users = await db.rawQuery('SELECT COUNT(*) AS count FROM users');

    final notes = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM personal_notes',
    );

    // Verify that foreign key support is enabled.

    final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');

    // Retrieve the current database version.

    final version = await db.rawQuery('PRAGMA user_version');

    debugPrint('======================================');
    debugPrint('DATABASE INITIALIZED SUCCESSFULLY');
    debugPrint('======================================');

    debugPrint('Database path: ${db.path}');
    debugPrint('Database version: $version');
    debugPrint('Database tables: $tables');

    debugPrint('Categories: ${categories.first['count']}');
    debugPrint('Registered users: ${users.first['count']}');
    debugPrint('Personal notes: ${notes.first['count']}');

    debugPrint('Foreign key status: $foreignKeys');

    debugPrint('======================================');
  }
}
