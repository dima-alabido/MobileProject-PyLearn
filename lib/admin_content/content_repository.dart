import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import 'models.dart';

/// An expected error whose message is shown to the user.
class ContentException implements Exception {
  final String message;
  const ContentException(this.message);
  @override
  String toString() => message;
}

class ContentRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<int> _count(DatabaseExecutor db, String sql, List<Object?> args) async =>
      Sqflite.firstIntValue(await db.rawQuery(sql, args)) ?? 0;

  Future<({int users, int lessons, int quizzes})> getCounts() async {
    final db = await _db;
    return (
      users: await _count(db, 'SELECT COUNT(*) FROM users', []),
      lessons: await _count(db, 'SELECT COUNT(*) FROM lessons', []),
      quizzes: await _count(db, 'SELECT COUNT(*) FROM quizzes', []),
    );
  }

  // ---------------- Categories ----------------

  Future<List<LessonCategory>> getCategories() async {
    final rows = await (await _db).rawQuery('''
      SELECT c.*, COUNT(l.id) AS lesson_count
      FROM categories c LEFT JOIN lessons l ON l.category_id = c.id
      GROUP BY c.id
      ORDER BY c.name
    ''');
    return rows.map(LessonCategory.fromMap).toList();
  }

  Future<void> saveCategory(String name, {int? id}) async {
    final clean = name.trim();
    if (clean.isEmpty) throw const ContentException('يرجى كتابة اسم التصنيف');

    await (await _db).transaction((txn) async {
      final duplicates = await _count(txn, '''
        SELECT COUNT(*) FROM categories
        WHERE name = ? COLLATE NOCASE AND id != ?
      ''', [clean, id ?? -1]);
      if (duplicates > 0) {
        throw const ContentException('اسم التصنيف مستخدم مسبقاً');
      }

      if (id == null) {
        await txn.insert('categories', {'name': clean});
      } else {
        await txn.update('categories', {'name': clean},
            where: 'id = ?', whereArgs: [id]);
      }
    });
  }

  Future<void> deleteCategory(int id) async {
    await (await _db).transaction((txn) async {
      final lessons = await _count(
          txn, 'SELECT COUNT(*) FROM lessons WHERE category_id = ?', [id]);
      if (lessons > 0) {
        throw const ContentException(
            'لا يمكن حذف تصنيف يحتوي دروساً. يجب نقل دروسه أولاً');
      }
      await txn.delete('categories', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ---------------- Lessons ----------------

  Future<List<Lesson>> getLessons() async {
    final rows = await (await _db).rawQuery('''
      SELECT l.*, c.name AS category_name
      FROM lessons l JOIN categories c ON c.id = l.category_id
      ORDER BY l.sort_order, l.id
    ''');
    return rows.map(Lesson.fromMap).toList();
  }

  Future<void> saveLesson(Lesson lesson) async {
    final db = await _db;
    if (lesson.id == null) {
      await db.insert('lessons', lesson.toMap()); // New lessons start as drafts
    } else {
      await db.update(
        'lessons',
        {...lesson.toMap(), 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [lesson.id],
      );
    }
  }

  /// Publishing sends a notification. Unpublishing a lesson also unpublishes
  /// its quizzes. Returns true if a notification was sent.
  Future<bool> setLessonPublished(int id, bool published) async {
    return (await _db).transaction((txn) async {
      await txn.update('lessons', {'is_published': published ? 1 : 0},
          where: 'id = ?', whereArgs: [id]);
      if (!published) {
        await txn.update('quizzes', {'is_published': 0},
            where: 'lesson_id = ?', whereArgs: [id]);
        return false;
      }
      final rows = await txn.query('lessons', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return false;
      return _notifyStudents(
          txn, 'درس جديد', 'تمت إضافة درس جديد: ${rows.first['title']}');
    });
  }

  /// Also deletes (cascade) the lesson's quizzes, results and progress.
  Future<void> deleteLesson(int id) async {
    await (await _db).delete('lessons', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Student Lessons ----------------

  // Get categories that contain published lessons only.
  Future<List<LessonCategory>> getStudentCategories() async {
    final rows = await (await _db).rawQuery('''
      SELECT c.id, c.name, COUNT(l.id) AS lesson_count
      FROM categories c
      INNER JOIN lessons l ON l.category_id = c.id
      WHERE l.is_published = 1
      GROUP BY c.id, c.name
      ORDER BY c.name
    ''');

    return rows.map(LessonCategory.fromMap).toList();
  }

  // Get published lessons, optionally filtered by category or search.
  Future<List<Lesson>> getStudentLessons({
    int? categoryId,
    String? search,
  }) async {
    final conditions = <String>['l.is_published = 1'];
    final args = <Object?>[];

    if (categoryId != null) {
      conditions.add('l.category_id = ?');
      args.add(categoryId);
    }

    if (search != null && search.trim().isNotEmpty) {
      conditions.add('l.title LIKE ?');
      args.add('%${search.trim()}%');
    }

    final rows = await (await _db).rawQuery('''
      SELECT l.*, c.name AS category_name
      FROM lessons l
      INNER JOIN categories c ON c.id = l.category_id
      WHERE ${conditions.join(' AND ')}
      ORDER BY l.sort_order, l.id
    ''', args);

    return rows.map(Lesson.fromMap).toList();
  }

  // Get one published lesson.
  Future<Lesson?> getStudentLessonDetails(int lessonId) async {
    final rows = await (await _db).rawQuery('''
      SELECT l.*, c.name AS category_name
      FROM lessons l
      INNER JOIN categories c ON c.id = l.category_id
      WHERE l.id = ? AND l.is_published = 1
      LIMIT 1
    ''', [lessonId]);

    if (rows.isEmpty) return null;

    return Lesson.fromMap(rows.first);
  }

  // ---------------- Student Favorites ----------------

  Future<bool> isFavorite(int userId, int lessonId) async {
    final count = Sqflite.firstIntValue(
      await (await _db).rawQuery('''
        SELECT COUNT(*) FROM favorites
        WHERE user_id = ? AND lesson_id = ?
      ''', [userId, lessonId]),
    ) ?? 0;

    return count > 0;
  }

  Future<void> toggleFavorite(int userId, int lessonId) async {
    final db = await _db;

    final exists = await isFavorite(userId, lessonId);

    if (exists) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND lesson_id = ?',
        whereArgs: [userId, lessonId],
      );
    } else {
      await db.insert('favorites', {
        'user_id': userId,
        'lesson_id': lessonId,
      });
    }
  }

  Future<List<Lesson>> getFavoriteLessons(int userId) async {
    final rows = await (await _db).rawQuery('''
      SELECT l.*, c.name AS category_name
      FROM favorites f
      INNER JOIN lessons l ON l.id = f.lesson_id
      INNER JOIN categories c ON c.id = l.category_id
      WHERE f.user_id = ? AND l.is_published = 1
      ORDER BY l.title
    ''', [userId]);

    return rows.map(Lesson.fromMap).toList();
  }

  // ---------------- Student Progress ----------------

  Future<Set<int>> getCompletedLessonIds(int userId) async {
    final rows = await (await _db).query(
      'progress',
      columns: ['lesson_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return rows.map((row) => row['lesson_id'] as int).toSet();
  }

  Future<bool> isLessonCompleted(int userId, int lessonId) async {
    final count = Sqflite.firstIntValue(
      await (await _db).rawQuery('''
        SELECT COUNT(*) FROM progress
        WHERE user_id = ? AND lesson_id = ?
      ''', [userId, lessonId]),
    ) ?? 0;

    return count > 0;
  }

  Future<void> markLessonCompleted(int userId, int lessonId) async {
    await (await _db).insert(
      'progress',
      {
        'user_id': userId,
        'lesson_id': lessonId,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> unmarkLessonCompleted(int userId, int lessonId) async {
    await (await _db).delete(
      'progress',
      where: 'user_id = ? AND lesson_id = ?',
      whereArgs: [userId, lessonId],
    );
  }

  // ---------------- Quizzes ----------------

  Future<List<Quiz>> getQuizzes() async {
    final rows = await (await _db).rawQuery('''
      SELECT q.*, l.title AS lesson_title,
             (SELECT COUNT(*) FROM questions WHERE quiz_id = q.id)
               AS question_count
      FROM quizzes q JOIN lessons l ON l.id = q.lesson_id
      ORDER BY q.id DESC
    ''');
    return rows.map(Quiz.fromMap).toList();
  }

  Future<bool> _hasAttempts(DatabaseExecutor db, int quizId) async =>
      await _count(
          db, 'SELECT COUNT(*) FROM results WHERE quiz_id = ?', [quizId]) >
      0;

  Future<void> saveQuiz({int? id, required int lessonId, required String title}) async {
    final clean = title.trim();
    if (clean.isEmpty) throw const ContentException('يرجى كتابة عنوان الاختبار');

    await (await _db).transaction((txn) async {
      if (id == null) {
        await txn.insert('quizzes', {'lesson_id': lessonId, 'title': clean});
        return;
      }

      final old = await txn.query('quizzes', where: 'id = ?', whereArgs: [id]);
      if (old.isEmpty) throw const ContentException('الاختبار غير موجود');

      final values = <String, Object?>{'title': clean, 'lesson_id': lessonId};
      if (old.first['lesson_id'] != lessonId) {
        if (await _hasAttempts(txn, id)) {
          throw const ContentException(
              'لا يمكن نقل اختبار له محاولات إلى درس آخر');
        }
        // A moved quiz returns to draft until it is published again
        values['is_published'] = 0;
      }
      await txn.update('quizzes', values, where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Publishing sends a notification. Returns true if one was sent.
  Future<bool> setQuizPublished(int id, bool published) async {
    return (await _db).transaction((txn) async {
      if (!published) {
        await txn.update('quizzes', {'is_published': 0},
            where: 'id = ?', whereArgs: [id]);
        return false;
      }
      final changed = await txn.rawUpdate('''
        UPDATE quizzes SET is_published = 1
        WHERE id = ?
          AND EXISTS (SELECT 1 FROM questions WHERE quiz_id = quizzes.id)
          AND EXISTS (SELECT 1 FROM lessons
                      WHERE id = quizzes.lesson_id AND is_published = 1)
      ''', [id]);
      if (changed == 0) {
        throw const ContentException(
            'للنشر: يلزم وجود سؤال واحد على الأقل، وأن يكون الدرس المرتبط منشوراً');
      }
      final rows = await txn.rawQuery('''
        SELECT q.title, l.title AS lesson_title
        FROM quizzes q JOIN lessons l ON l.id = q.lesson_id
        WHERE q.id = ?
      ''', [id]);
      return _notifyStudents(txn, 'اختبار جديد',
          'تمت إضافة اختبار جديد: ${rows.first['title']} (درس: ${rows.first['lesson_title']})');
    });
  }

  /// Also deletes the quiz's questions and results.
  Future<void> deleteQuiz(int id) async {
    await (await _db).delete('quizzes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Questions ----------------

  Future<List<Question>> getQuestions(int quizId) async {
    final rows = await (await _db).query('questions',
        where: 'quiz_id = ?', whereArgs: [quizId], orderBy: 'id');
    return rows.map(Question.fromMap).toList();
  }

  Future<void> _ensureNoAttempts(DatabaseExecutor db, int quizId) async {
    if (await _hasAttempts(db, quizId)) {
      throw const ContentException(
          'توجد محاولات لهذا الاختبار، لذلك لا يمكن تغيير أسئلته');
    }
  }

  Future<void> saveQuestion(Question question) async {
    await (await _db).transaction((txn) async {
      await _ensureNoAttempts(txn, question.quizId);
      if (question.id == null) {
        await txn.insert('questions', question.toMap());
      } else {
        await txn.update('questions', question.toMap(),
            where: 'id = ?', whereArgs: [question.id]);
      }
    });
  }

  Future<void> deleteQuestion(Question question) async {
    await (await _db).transaction((txn) async {
      await _ensureNoAttempts(txn, question.quizId);
      final lastOfPublished = await _count(txn, '''
        SELECT COUNT(*) FROM quizzes
        WHERE id = ? AND is_published = 1
          AND (SELECT COUNT(*) FROM questions WHERE quiz_id = quizzes.id) = 1
      ''', [question.quizId]);
      if (lastOfPublished > 0) {
        throw const ContentException(
            'هذا آخر سؤال في اختبار منشور. يجب إلغاء النشر أولاً');
      }
      await txn.delete('questions', where: 'id = ?', whereArgs: [question.id]);
    });
  }

  // ---------------- Notifications ----------------

  /// Notifies active students. The same text is not sent twice, so publishing
  /// again does not repeat it. Nothing is saved if there are no students.
  Future<bool> _notifyStudents(
      DatabaseExecutor db, String title, String body) async {
    final sent = await _count(db,
        'SELECT COUNT(*) FROM notifications WHERE title = ? AND body = ?',
        [title, body]);
    final students = await _count(db,
        "SELECT COUNT(*) FROM users WHERE role = 'student' AND is_active = 1",
        []);
    if (sent > 0 || students == 0) return false;

    final id =
        await db.insert('notifications', {'title': title, 'body': body});
    await db.rawInsert('''
      INSERT INTO user_notifications (notification_id, user_id)
      SELECT ?, id FROM users WHERE role = 'student' AND is_active = 1
    ''', [id]);
    return true;
  }

  /// Also removes it (cascade) from every recipient.
  Future<void> deleteNotification(int id) async {
    await (await _db)
        .delete('notifications', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getSentNotifications() async =>
      (await _db).query('notifications', orderBy: 'id DESC');
}
