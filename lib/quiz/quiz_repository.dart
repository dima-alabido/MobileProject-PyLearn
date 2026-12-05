import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import 'quiz_models.dart';

/// عمليات SQLite الخاصة بالاختبارات والنتائج والتقدم.
/// يستخدم الداتابيس المشتركة (DatabaseHelper) وجداولها:
/// quizzes, questions, results, result_answers, progress, lessons.
class QuizRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  // ------------------------------------------------------------ الاختبارات
  /// الاختبارات المنشورة فقط، ودرسها منشور، وفيها أسئلة.
  Future<List<QuizItem>> getPublishedQuizzes() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT q.id, q.lesson_id, q.title,
             (SELECT COUNT(*) FROM questions x WHERE x.quiz_id = q.id) AS question_count
      FROM quizzes q
      JOIN lessons l ON l.id = q.lesson_id
      WHERE q.is_published = 1 AND l.is_published = 1
      ORDER BY l.sort_order, q.id''');
    return rows.map(QuizItem.fromMap).toList();
  }

  Future<List<QuizQuestion>> getQuestions(int quizId) async {
    final db = await _db;
    final rows = await db.query('questions', where: 'quiz_id = ?', whereArgs: [quizId], orderBy: 'id');
    return rows.map(QuizQuestion.fromMap).toList();
  }

  // ------------------------------------------------------------ حساب النتيجة وحفظها
  /// answers: رقم السؤال -> رقم الخيار (0..3).
  /// تحسب الدرجة، وتحفظ المحاولة (results) وإجاباتها (result_answers) في transaction واحدة.
  Future<int> submitAttempt({
    required int userId,
    required int quizId,
    required List<QuizQuestion> questions,
    required Map<int, int> answers,
  }) async {
    final db = await _db;
    int score = 0;
    for (final q in questions) {
      if (answers[q.id] == q.correctIndex) score++;
    }
    return db.transaction<int>((txn) async {
      final resultId = await txn.insert('results', {
        'user_id': userId,
        'quiz_id': quizId,
        'score': score,
        'total': questions.length,
      });
      for (final q in questions) {
        final selected = answers[q.id];
        if (selected == null) continue; // الجدول لا يقبل إجابة فارغة
        await txn.insert('result_answers', {
          'result_id': resultId,
          'question_id': q.id,
          'selected_option': QuizQuestion.letters[selected],
        });
      }
      return resultId;
    });
  }

  Future<Attempt?> getAttempt(int resultId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT r.*, q.title FROM results r
      JOIN quizzes q ON q.id = r.quiz_id
      WHERE r.id = ?''', [resultId]);
    return rows.isEmpty ? null : Attempt.fromMap(rows.first);
  }

  /// المراجعة: كل أسئلة الاختبار مع الإجابة المختارة
  Future<List<AnswerReview>> getAttemptReview(int resultId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT q.*, ra.selected_option FROM questions q
      LEFT JOIN result_answers ra ON ra.question_id = q.id AND ra.result_id = ?
      WHERE q.quiz_id = (SELECT quiz_id FROM results WHERE id = ?)
      ORDER BY q.id''', [resultId, resultId]);
    return rows.map((r) {
      final letter = r['selected_option'] as String?;
      return AnswerReview(
        question: QuizQuestion.fromMap(r),
        selectedIndex: letter == null ? -1 : QuizQuestion.letters.indexOf(letter),
      );
    }).toList();
  }

  // ------------------------------------------------------------ التقدم
  Future<List<Attempt>> getUserAttempts(int userId, {int? limit}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT r.*, q.title FROM results r
      JOIN quizzes q ON q.id = r.quiz_id
      WHERE r.user_id = ?
      ORDER BY r.taken_at DESC, r.id DESC
      ${limit != null ? 'LIMIT $limit' : ''}''', [userId]);
    return rows.map(Attempt.fromMap).toList();
  }

  Future<ProgressSummary> getProgress(int userId) async {
    final db = await _db;
    final done = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM progress WHERE user_id = ?', [userId])) ??
        0;
    final totalLessons =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM lessons WHERE is_published = 1')) ?? 0;
    final all = await getUserAttempts(userId);
    final avg = all.isEmpty ? 0.0 : all.map((a) => a.percent).reduce((a, b) => a + b) / all.length;
    return ProgressSummary(
      completedLessons: done,
      totalLessons: totalLessons,
      attemptsCount: all.length,
      averagePercent: avg,
      recentAttempts: all.take(5).toList(),
    );
  }
}
