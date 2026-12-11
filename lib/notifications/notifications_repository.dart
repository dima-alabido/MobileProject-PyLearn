import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class StudentNotification {
  final int id;
  final String title;
  final String body;
  final String createdAt;
  final bool isRead;

  const StudentNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });
}

/// Reads and updates the notifications of one student.
class NotificationsRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  /// Follows the notifications switch in the settings page.
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  Future<List<StudentNotification>> getForUser(int userId) async {
    final rows = await (await _db).rawQuery('''
      SELECT n.id, n.title, n.body, n.created_at, un.is_read
      FROM user_notifications un
      INNER JOIN notifications n ON n.id = un.notification_id
      WHERE un.user_id = ?
      ORDER BY n.id DESC
    ''', [userId]);

    return rows
        .map((r) => StudentNotification(
              id: r['id'] as int,
              title: r['title'] as String,
              body: r['body'] as String,
              createdAt: (r['created_at'] as String?) ?? '',
              isRead: r['is_read'] == 1,
            ))
        .toList();
  }

  Future<int> unreadCount(int userId) async =>
      Sqflite.firstIntValue(await (await _db).rawQuery('''
        SELECT COUNT(*) FROM user_notifications
        WHERE user_id = ? AND is_read = 0
      ''', [userId])) ??
      0;

  Future<void> markRead(int userId, int notificationId) async {
    await (await _db).update(
      'user_notifications',
      {'is_read': 1},
      where: 'user_id = ? AND notification_id = ?',
      whereArgs: [userId, notificationId],
    );
  }

  Future<void> markAllRead(int userId) async {
    await (await _db).update(
      'user_notifications',
      {'is_read': 1},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
