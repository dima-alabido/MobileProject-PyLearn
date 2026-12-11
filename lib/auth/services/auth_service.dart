

import 'package:sqflite/sqflite.dart';

import '../../database/database_helper.dart';
import 'password_service.dart';

class AuthService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  // Register a new student.
  Future<bool> registerStudent({
    required String name,
    required String email,
    required String password,
  }) async {
    final passwordData = await PasswordService.hashPassword(password);

    try {
      await _database.createStudent(
        name: name,
        email: email,
        passwordHash: passwordData['hash']!,
        passwordSalt: passwordData['salt']!,
      );

      return true;
    } on DatabaseException {
      // For example, the email may already exist.
      return false;
    }
  }

  // Log in an existing active user.
  Future<Map<String, Object?>?> login({
    required String email,
    required String password,
  }) async {
    final db = await _database.database;

    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (results.isEmpty) return null;

    final user = results.first;

    // Reject deactivated accounts.
    if ((user['is_active'] as int? ?? 1) == 0) {
      return null;
    }

    final isPasswordCorrect =
        await PasswordService.verifyPassword(
      password: password,
      storedHash: user['password_hash'] as String,
      storedSalt: user['password_salt'] as String,
    );

    if (!isPasswordCorrect) return null;

    // Never return the password hash or salt.
    return {
      'id': user['id'],
      'name': user['name'],
      'email': user['email'],
      'role': user['role'],
    };
  }
}
