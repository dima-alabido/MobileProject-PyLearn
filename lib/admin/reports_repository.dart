import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

enum ReportPeriod {
  today,
  last7Days,
  last30Days,
  allTime,
}

class ReportSummary {
  final int totalUsers;
  final int activeUsers;
  final int totalLessons;
  final int totalQuizzes;

  final int totalLessonCompletions;
  final String? mostCompletedLesson;
  final int mostCompletedLessonCount;
  final double lessonCompletionRate;

  const ReportSummary({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalLessons,
    required this.totalQuizzes,
    required this.totalLessonCompletions,
    required this.mostCompletedLesson,
    required this.mostCompletedLessonCount,
    required this.lessonCompletionRate,
  });
}

class QuizPerformance {
  final int attempts;
  final double averageScore;
  final double highestScore;
  final double lowestScore;

  const QuizPerformance({
    required this.attempts,
    required this.averageScore,
    required this.highestScore,
    required this.lowestScore,
  });
}

class ActivityPoint {
  final DateTime date;
  final int count;

  const ActivityPoint({
    required this.date,
    required this.count,
  });
}

class ReportsRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  String _dateString(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _startDate(ReportPeriod period) {
    final today = _today();

    switch (period) {
      case ReportPeriod.today:
        return today;
      case ReportPeriod.last7Days:
        return today.subtract(const Duration(days: 6));
      case ReportPeriod.last30Days:
        return today.subtract(const Duration(days: 29));
      case ReportPeriod.allTime:
        return today;
    }
  }

  /// Adds a bounded date range for recent periods.
  /// All-time queries intentionally have no date restriction.
  String _dateCondition(String column, ReportPeriod period) {
    if (period == ReportPeriod.allTime) {
      return '';
    }

    return ' AND date($column) >= date(?) AND date($column) <= date(?)';
  }

  List<Object?> _dateArguments(ReportPeriod period) {
    if (period == ReportPeriod.allTime) {
      return [];
    }

    return [
      _dateString(_startDate(period)),
      _dateString(_today()),
    ];
  }

  Future<int> _count(
    String sql, [
    List<Object?> args = const [],
  ]) async {
    final db = await _db;
    final result = await db.rawQuery(sql, args);

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Overall totals and lesson statistics for the selected period.
  // User, lesson, and quiz totals remain overall totals.
  Future<ReportSummary> getSummary({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;

    final totalUsers = await _count(
      "SELECT COUNT(*) FROM users WHERE role = 'student'",
    );

    final activeUsers = await _count(
      "SELECT COUNT(*) FROM users "
      "WHERE role = 'student' AND is_active = 1",
    );

    final totalLessons = await _count(
      'SELECT COUNT(*) FROM lessons',
    );

    final totalQuizzes = await _count(
      'SELECT COUNT(*) FROM quizzes',
    );

    final totalLessonCompletions = await _count(
      '''
      SELECT COUNT(*)
      FROM progress
      WHERE 1 = 1
      ${_dateCondition('completed_at', period)}
      ''',
      _dateArguments(period),
    );

    final mostCompletedRows = await db.rawQuery(
      '''
      SELECT
        l.title AS lesson_title,
        COUNT(*) AS completion_count
      FROM progress p
      INNER JOIN lessons l ON l.id = p.lesson_id
      WHERE 1 = 1
      ${_dateCondition('p.completed_at', period)}
      GROUP BY p.lesson_id, l.title
      ORDER BY completion_count DESC, l.title COLLATE NOCASE ASC
      LIMIT 1
      ''',
      _dateArguments(period),
    );

    final mostCompletedLesson = mostCompletedRows.isEmpty
        ? null
        : mostCompletedRows.first['lesson_title'] as String?;

    final mostCompletedLessonCount = mostCompletedRows.isEmpty
        ? 0
        : (mostCompletedRows.first['completion_count'] as num).toInt();

    final possibleCompletions = totalUsers * totalLessons;
    final lessonCompletionRate = possibleCompletions == 0
        ? 0.0
        : (totalLessonCompletions / possibleCompletions) * 100.0;

    return ReportSummary(
      totalUsers: totalUsers,
      activeUsers: activeUsers,
      totalLessons: totalLessons,
      totalQuizzes: totalQuizzes,
      totalLessonCompletions: totalLessonCompletions,
      mostCompletedLesson: mostCompletedLesson,
      mostCompletedLessonCount: mostCompletedLessonCount,
      lessonCompletionRate: lessonCompletionRate,
    );
  }

  // Quiz performance during the selected period.
  Future<QuizPerformance> getQuizPerformance({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;

    final rows = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS attempts,
        COALESCE(AVG(score * 100.0 / total), 0) AS average_score,
        COALESCE(MAX(score * 100.0 / total), 0) AS highest_score,
        COALESCE(MIN(score * 100.0 / total), 0) AS lowest_score
      FROM results
      WHERE total > 0
      ${_dateCondition('taken_at', period)}
      ''',
      _dateArguments(period),
    );

    final row = rows.first;

    return QuizPerformance(
      attempts: (row['attempts'] as num?)?.toInt() ?? 0,
      averageScore: (row['average_score'] as num?)?.toDouble() ?? 0,
      highestScore: (row['highest_score'] as num?)?.toDouble() ?? 0,
      lowestScore: (row['lowest_score'] as num?)?.toDouble() ?? 0,
    );
  }

  // Finds the earliest date with recorded activity.
  Future<DateTime> _getEarliestActivityDate(Database db) async {
    final result = await db.rawQuery(
      '''
      SELECT MIN(activity_date) AS earliest_date
      FROM (
        SELECT date(taken_at) AS activity_date
        FROM results
        WHERE taken_at IS NOT NULL

        UNION ALL

        SELECT date(completed_at) AS activity_date
        FROM progress
        WHERE completed_at IS NOT NULL
      )
      WHERE activity_date IS NOT NULL
      ''',
    );

    final earliestDate = result.first['earliest_date'] as String?;

    if (earliestDate == null) {
      return _today();
    }

    return DateTime.parse(earliestDate);
  }

  // Activity includes quiz attempts and lesson completions.
  Future<List<ActivityPoint>> getActivity({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;
    final today = _today();

    final start = period == ReportPeriod.allTime
        ? await _getEarliestActivityDate(db)
        : _startDate(period);

    final startString = _dateString(start);
    final todayString = _dateString(today);

    final rows = await db.rawQuery(
      '''
      SELECT
        activity_date,
        SUM(activity_count) AS total
      FROM (
        SELECT
          date(taken_at) AS activity_date,
          COUNT(*) AS activity_count
        FROM results
        WHERE date(taken_at) >= date(?)
          AND date(taken_at) <= date(?)
        GROUP BY date(taken_at)

        UNION ALL

        SELECT
          date(completed_at) AS activity_date,
          COUNT(*) AS activity_count
        FROM progress
        WHERE date(completed_at) >= date(?)
          AND date(completed_at) <= date(?)
        GROUP BY date(completed_at)
      )
      GROUP BY activity_date
      ORDER BY activity_date
      ''',
      [startString, todayString, startString, todayString],
    );

    final counts = <String, int>{};

    for (final row in rows) {
      final date = row['activity_date'] as String?;

      if (date != null) {
        counts[date] = (row['total'] as num?)?.toInt() ?? 0;
      }
    }

    final points = <ActivityPoint>[];
    var current = start;

    while (!current.isAfter(today)) {
      final key = _dateString(current);

      points.add(
        ActivityPoint(
          date: current,
          count: counts[key] ?? 0,
        ),
      );

      current = current.add(const Duration(days: 1));
    }

    return points;
  }
}


