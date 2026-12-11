
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../auth/services/password_service.dart';
import 'seed_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Future<Database>? _database;

  DatabaseHelper._init();

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final db = await _initDB('pylearn.db');
    await _createDefaultAdmins(db);
    try {
      await SeedService.loadIfEmpty(db);
    } catch (e) {
      debugPrint('Seed data was not loaded: $e');
    }
    return db;
  }

  Future<Database> _initDB(String fileName) async {
    final options = OpenDatabaseOptions(
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );

    if (kIsWeb) {
      return databaseFactoryFfiWeb.openDatabase(
        fileName,
        options: options,
      );
    }

    final dbPath = await getDatabasesPath();

    return openDatabase(
      join(dbPath, fileName),
      version: options.version,
      onConfigure: options.onConfigure,
      onCreate: options.onCreate,
      onUpgrade: options.onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    for (final statement in _schema) {
      await db.execute(statement);
    }
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      final columns = await db.rawQuery('PRAGMA table_info(users)');

      final hasActive = columns.any(
        (column) => column['name'] == 'is_active',
      );

      if (!hasActive) {
        await db.execute(
          'ALTER TABLE users ADD COLUMN is_active INTEGER NOT NULL '
          'DEFAULT 1 CHECK (is_active IN (0,1))',
        );
      }

      for (final statement in _schema.skip(1)) {
        await db.execute(
          statement.replaceFirst(
            'CREATE TABLE',
            'CREATE TABLE IF NOT EXISTS',
          ),
        );
      }
    }
  }

  Future<void> _createDefaultAdmins(Database db) async {
    final admins = [
      {'name': 'Fatimah', 'email': 'fatimah@pylearn.com'},
      {'name': 'Zahra', 'email': 'zahra@pylearn.com'},
    ];

    for (final admin in admins) {
      final email = admin['email']!;

      final existing = await db.query(
        'users',
        columns: ['id'],
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      if (existing.isNotEmpty) continue;

      final passwordData =
          await PasswordService.hashPassword('12345678');

      await db.insert('users', {
        'name': admin['name'],
        'email': email,
        'password_hash': passwordData['hash']!,
        'password_salt': passwordData['salt']!,
        'role': 'admin',
      });
    }
  }

  // ---------------------------------------------------------------------------
  // User management
  // ---------------------------------------------------------------------------

  Future<List<Map<String, Object?>>> getUsers({
    String? role,
  }) async {
    final db = await database;

    return db.query(
      'users',
      columns: ['id', 'name', 'email', 'role', 'is_active'],
      where: role == null ? null : 'role = ?',
      whereArgs: role == null ? null : [role],
      orderBy: 'name COLLATE NOCASE ASC',
    );
  }

  Future<int> getUserCount({String? role}) async {
    final db = await database;

    final result = await db.rawQuery(
      role == null
          ? 'SELECT COUNT(*) AS count FROM users'
          : 'SELECT COUNT(*) AS count FROM users WHERE role = ?',
      role == null ? null : [role],
    );

    return (result.first['count'] as int?) ?? 0;
  }

  Future<List<Map<String, Object?>>> getStudents() {
    return getUsers(role: 'student');
  }

  Future<int> getStudentCount() {
    return getUserCount(role: 'student');
  }

  Future<int> createStudent({
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final db = await database;

    return db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'role': 'student',
      'is_active': 1,
    });
  }

  Future<int> createAdmin({
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final db = await database;

    return db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'role': 'admin',
      'is_active': 1,
    });
  }

  Future<int> updateUser({
    required int id,
    required String name,
    required String email,
  }) async {
    final db = await database;

    return db.update(
      'users',
      {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> setUserActive({
    required int id,
    required bool active,
  }) async {
    final db = await database;

    return db.update(
      'users',
      {'is_active': active ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;

    return db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePassword({
    required int id,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final db = await database;

    return db.update(
      'users',
      {
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------------------------------------------------------------
  // Database schema
  // ---------------------------------------------------------------------------

  static const List<String> _schema = [
    '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      password_salt TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student','admin')),
      is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1))
    )
    ''',
    '''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    )
    ''',
    '''
    CREATE TABLE lessons (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
      title TEXT NOT NULL,
      content TEXT NOT NULL,
      code_example TEXT,
      code_output TEXT,
      sort_order INTEGER NOT NULL DEFAULT 0,
      is_published INTEGER NOT NULL DEFAULT 0 CHECK (is_published IN (0,1)),
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT
    )
    ''',
    '''
    CREATE TABLE quizzes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
      title TEXT NOT NULL,
      is_published INTEGER NOT NULL DEFAULT 0 CHECK (is_published IN (0,1)),
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    ''',
    '''
    CREATE TABLE questions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      quiz_id INTEGER NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
      question_text TEXT NOT NULL,
      code_snippet TEXT,
      option_a TEXT NOT NULL,
      option_b TEXT NOT NULL,
      option_c TEXT NOT NULL,
      option_d TEXT NOT NULL,
      correct_option TEXT NOT NULL CHECK (correct_option IN ('a','b','c','d'))
    )
    ''',
    '''
    CREATE TABLE notifications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      body TEXT NOT NULL,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    ''',
    '''
    CREATE TABLE user_notifications (
      notification_id INTEGER NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      is_read INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0,1)),
      PRIMARY KEY (notification_id, user_id)
    )
    ''',
    '''
    CREATE TABLE favorites (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
      PRIMARY KEY (user_id, lesson_id)
    )
    ''',
    '''
    CREATE TABLE progress (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
      completed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, lesson_id)
    )
    ''',
    '''
    CREATE TABLE results (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      quiz_id INTEGER NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
      score INTEGER NOT NULL,
      total INTEGER NOT NULL,
      taken_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    ''',
    '''
    CREATE TABLE result_answers (
      result_id INTEGER NOT NULL REFERENCES results(id) ON DELETE CASCADE,
      question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
      selected_option TEXT NOT NULL CHECK (selected_option IN ('a','b','c','d')),
      PRIMARY KEY (result_id, question_id)
    )
    ''',
  ];
}




