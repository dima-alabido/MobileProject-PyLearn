
import 'package:material_ui/material_ui.dart';

import 'notifications_repository.dart';

/// Bell button for the student home header. Shows the unread count.
class NotificationBell extends StatefulWidget {
  final int userId;

  const NotificationBell({super.key, required this.userId});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  final _repo = NotificationsRepository();
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final enabled = await _repo.isEnabled();
      final count = enabled ? await _repo.unreadCount(widget.userId) : 0;
      if (mounted) setState(() => _unread = count);
    } catch (_) {
      // The bell simply shows no badge if the count cannot be read
    }
  }

  Future<void> _open() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentNotificationsPage(userId: widget.userId),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white.withValues(alpha: 0.18),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'الإشعارات',
            onPressed: _open,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
        ),
        if (_unread > 0)
          Positioned(
            top: 2,
            right: 2,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5484D),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  _unread > 99 ? '99+' : '$_unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class StudentNotificationsPage extends StatefulWidget {
  final int userId;

  const StudentNotificationsPage({super.key, required this.userId});

  @override
  State<StudentNotificationsPage> createState() =>
      _StudentNotificationsPageState();
}

class _StudentNotificationsPageState
    extends State<StudentNotificationsPage> {
  final _repo = NotificationsRepository();

  late Future<({bool enabled, List<StudentNotification> items})> _future =
      _load();

  Future<({bool enabled, List<StudentNotification> items})> _load() async {
    final enabled = await _repo.isEnabled();
    final items = enabled
        ? await _repo.getForUser(widget.userId)
        : <StudentNotification>[];

    return (enabled: enabled, items: items);
  }

  Future<void> _reload() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _open(StudentNotification n) async {
    if (n.isRead) return;

    await _repo.markRead(widget.userId, n.id);

    if (mounted) await _reload();
  }

  Future<void> _markAll() async {
    await _repo.markAllRead(widget.userId);

    if (mounted) await _reload();
  }

  String _date(String value) =>
      value.length >= 16 ? value.substring(0, 16) : value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: colors.onSurface),
          title: Text(
            'الإشعارات',
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            TextButton(
              onPressed: _markAll,
              child: Text(
                'قراءة الكل',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        body: FutureBuilder<
            ({bool enabled, List<StudentNotification> items})>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: CircularProgressIndicator(
                  color: colors.primary,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'تعذر تحميل الإشعارات',
                  style: TextStyle(color: colors.onSurface),
                ),
              );
            }

            final data = snapshot.data!;

            final String? emptyText = !data.enabled
                ? 'الإشعارات متوقفة من الإعدادات'
                : data.items.isEmpty
                    ? 'لا توجد إشعارات'
                    : null;

            return RefreshIndicator(
              color: colors.primary,
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (emptyText != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 120),
                      child: Center(
                        child: Text(
                          emptyText,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  for (final n in data.items) _card(n, theme, isDark),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _card(
    StudentNotification n,
    ThemeData theme,
    bool isDark,
  ) {
    final colors = theme.colorScheme;

    final cardColor = n.isRead
        ? colors.surface
        : isDark
            ? colors.primaryContainer.withValues(alpha: 0.45)
            : const Color(0xFFE9EFFF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(n),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                n.title.contains('اختبار')
                    ? Icons.quiz_outlined
                    : Icons.menu_book_outlined,
                color: colors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight:
                            n.isRead ? FontWeight.w500 : FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _date(n.createdAt),
                      style: TextStyle(
                        color: colors.onSurfaceVariant.withValues(
                          alpha: 0.75,
                        ),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (!n.isRead)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: CircleAvatar(
                    radius: 5,
                    backgroundColor: colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
