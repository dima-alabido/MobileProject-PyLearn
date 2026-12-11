import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../auth/services/password_service.dart';

const seedAsset = 'assets/pylearn_seed.json';

/// Loads the bundled starter data so every device begins with the same
/// content. Existing data is never overwritten.
class SeedService {
  /// Runs only when there are no categories and no lessons yet.
  static Future<void> loadIfEmpty(Database db) async {
    final existing = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT (SELECT COUNT(*) FROM categories) + '
            '(SELECT COUNT(*) FROM lessons)')) ??
        0;
    if (existing > 0) return;
    await _import(db, jsonDecode(await rootBundle.loadString(seedAsset)));
  }

  static List _rows(Map data, String key) => (data[key] as List?) ?? [];

  static Future<void> _import(Database db, Object? decoded) async {
    if (decoded is! Map || decoded['data'] is! Map) {
      throw const FormatException('Invalid seed file');
    }
    final data = decoded['data'] as Map;

    // Passwords in the seed file are test passwords, hashed before saving
    final users = <Map<String, Object?>>[];
    for (final u in _rows(data, 'users')) {
      u as Map;
      final hashed = await PasswordService.hashPassword(u['password'] as String);
      users.add({
        'name': u['name'],
        'email': (u['email'] as String).trim().toLowerCase(),
        'password_hash': hashed['hash'],
        'password_salt': hashed['salt'],
        'role': u['role'] == 'admin' ? 'admin' : 'student',
      });
    }

    await db.transaction((txn) async {
      for (final u in users) {
        await txn.insert('users', u,
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      // Ids in the file only link rows together; new ids are generated here
      final categoryIds = <Object?, int>{};
      for (final c in _rows(data, 'categories')) {
        c as Map;
        final name = (c['name'] as String).trim();
        final found = await txn.query('categories',
            where: 'name = ? COLLATE NOCASE', whereArgs: [name], limit: 1);
        categoryIds[c['id']] = found.isEmpty
            ? await txn.insert('categories', {'name': name})
            : found.first['id'] as int;
      }

      final lessonIds = <Object?, int>{};
      for (final l in _rows(data, 'lessons')) {
        l as Map;
        final categoryId = categoryIds[l['category_id']];
        if (categoryId == null) continue;
        final title = (l['title'] as String).trim();
        final found = await txn.query('lessons',
            where: 'category_id = ? AND title = ?',
            whereArgs: [categoryId, title],
            limit: 1);
        lessonIds[l['id']] = found.isEmpty
            ? await txn.insert('lessons', {
                'category_id': categoryId,
                'title': title,
                'content': (l['content'] as String?) ?? '',
                'code_example': l['code_example'],
                'code_output': l['code_output'],
                'sort_order': (l['sort_order'] as int?) ?? 0,
                'is_published': l['is_published'] == 1 ? 1 : 0,
              })
            : found.first['id'] as int;
      }

      final quizIds = <Object?, int>{};
      final newQuizzes = <int>{};
      for (final q in _rows(data, 'quizzes')) {
        q as Map;
        final lessonId = lessonIds[q['lesson_id']];
        if (lessonId == null) continue;
        final title = (q['title'] as String).trim();
        final found = await txn.query('quizzes',
            where: 'lesson_id = ? AND title = ?',
            whereArgs: [lessonId, title],
            limit: 1);
        if (found.isEmpty) {
          final id = await txn.insert('quizzes', {
            'lesson_id': lessonId,
            'title': title,
            'is_published': q['is_published'] == 1 ? 1 : 0,
          });
          quizIds[q['id']] = id;
          newQuizzes.add(id);
        } else {
          quizIds[q['id']] = found.first['id'] as int;
        }
      }

      for (final x in _rows(data, 'questions')) {
        x as Map;
        final quizId = quizIds[x['quiz_id']];
        if (quizId == null || !newQuizzes.contains(quizId)) continue;
        await txn.insert('questions', {
          'quiz_id': quizId,
          'question_text': x['question_text'] as String,
          'code_snippet': x['code_snippet'],
          'option_a': x['option_a'] as String,
          'option_b': x['option_b'] as String,
          'option_c': x['option_c'] as String,
          'option_d': x['option_d'] as String,
          'correct_option': x['correct_option'] as String,
        });
      }

      for (final n in _rows(data, 'notifications')) {
        n as Map;
        final title = n['title'] as String;
        final body = n['body'] as String;
        final duplicates = Sqflite.firstIntValue(await txn.rawQuery(
                'SELECT COUNT(*) FROM notifications WHERE title = ? AND body = ?',
                [title, body])) ??
            0;
        if (duplicates > 0) continue;
        final id = await txn
            .insert('notifications', {'title': title, 'body': body});
        await txn.rawInsert('''
          INSERT INTO user_notifications (notification_id, user_id)
          SELECT ?, id FROM users WHERE role = 'student' AND is_active = 1
        ''', [id]);
      }
    });
  }
}
