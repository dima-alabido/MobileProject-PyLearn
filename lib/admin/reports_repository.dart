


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
  final int completedLessons;

  const ReportSummary({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalLessons,
    required this.totalQuizzes,
    required this.completedLessons,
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

  // Converts a date to YYYY-MM-DD.
  String _dateString(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Gets the starting date for the selected period.
  DateTime _startDate(ReportPeriod period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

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

  // Creates the SQL date condition.
  String _dateCondition(String column, ReportPeriod period) {
    if (period == ReportPeriod.allTime) {
      return '';
    }

    return ' AND date($column) >= date(?)';
  }

  // Provides the date arguments for SQL queries.
  List<Object?> _dateArguments(ReportPeriod period) {
    if (period == ReportPeriod.allTime) {
      return [];
    }

    return [_dateString(_startDate(period))];
  }

  // Executes a COUNT query.
  Future<int> _count(
    String sql, [
    List<Object?> args = const [],
  ]) async {
    final db = await _db;
    final result = await db.rawQuery(sql, args);

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Overall and period-based summary.
  Future<ReportSummary> getSummary({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;

    // Overall number of student accounts.
    final totalUsers = await _count(
      "SELECT COUNT(*) FROM users WHERE role = 'student'",
    );

    // Overall number of active student accounts.
    final activeUsers = await _count(
      "SELECT COUNT(*) FROM users "
      "WHERE role = 'student' AND is_active = 1",
    );

    // Overall number of lessons.
    final totalLessons = await _count(
      'SELECT COUNT(*) FROM lessons',
    );

    // Overall number of quizzes.
    final totalQuizzes = await _count(
      'SELECT COUNT(*) FROM quizzes',
    );

    // Completed lessons within the selected period.
    final completedLessons = Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*)
            FROM progress
            WHERE 1 = 1
            ${_dateCondition('completed_at', period)}
            ''',
            _dateArguments(period),
          ),
        ) ??
        0;

    return ReportSummary(
      totalUsers: totalUsers,
      activeUsers: activeUsers,
      totalLessons: totalLessons,
      totalQuizzes: totalQuizzes,
      completedLessons: completedLessons,
    );
  }

  // Quiz performance within the selected period.
  Future<QuizPerformance> getQuizPerformance({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;

    final rows = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS attempts,

        COALESCE(
          AVG(score * 100.0 / total),
          0
        ) AS average_score,

        COALESCE(
          MAX(score * 100.0 / total),
          0
        ) AS highest_score,

        COALESCE(
          MIN(score * 100.0 / total),
          0
        ) AS lowest_score

      FROM results
      WHERE total > 0
      ${_dateCondition('taken_at', period)}
      ''',
      _dateArguments(period),
    );

    final row = rows.first;

    return QuizPerformance(
      attempts: (row['attempts'] as num?)?.toInt() ?? 0,
      averageScore:
          (row['average_score'] as num?)?.toDouble() ?? 0,
      highestScore:
          (row['highest_score'] as num?)?.toDouble() ?? 0,
      lowestScore:
          (row['lowest_score'] as num?)?.toDouble() ?? 0,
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
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }

    return DateTime.parse(earliestDate);
  }

  // User activity within the selected period.
  // Activity includes quiz attempts and completed lessons.
  Future<List<ActivityPoint>> getActivity({
    ReportPeriod period = ReportPeriod.last30Days,
  }) async {
    final db = await _db;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Use the earliest recorded activity for All Time.
    final start = period == ReportPeriod.allTime
        ? await _getEarliestActivityDate(db)
        : _startDate(period);

    final startString = _dateString(start);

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
        GROUP BY date(taken_at)

        UNION ALL

        SELECT
          date(completed_at) AS activity_date,
          COUNT(*) AS activity_count
        FROM progress
        WHERE date(completed_at) >= date(?)
        GROUP BY date(completed_at)
      )
      GROUP BY activity_date
      ORDER BY activity_date
      ''',
      [startString, startString],
    );

    // Store activity counts by date.
    final counts = <String, int>{};

    for (final row in rows) {
      final date = row['activity_date'] as String?;

      if (date != null) {
        counts[date] =
            (row['total'] as num?)?.toInt() ?? 0;
      }
    }

    // Build chart points, including days with zero activity.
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

