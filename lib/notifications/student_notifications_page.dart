import 'package:material_ui/material_ui.dart';

import 'notifications_repository.dart';

const _navy = Color(0xFF1D3557);
const _blue = Color(0xFF3157B7);
const _background = Color(0xFFF4F5FC);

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
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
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

class _StudentNotificationsPageState extends State<StudentNotificationsPage> {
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          elevation: 0,
          iconTheme: const IconThemeData(color: _navy),
          title: const Text(
            'الإشعارات',
            style: TextStyle(color: _navy, fontWeight: FontWeight.bold),
          ),
          actions: [
            TextButton(
              onPressed: _markAll,
              child: const Text('قراءة الكل', style: TextStyle(color: _blue)),
            ),
          ],
        ),
        body: FutureBuilder<({bool enabled, List<StudentNotification> items})>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: _blue),
              );
            }
            if (snapshot.hasError) {
              return const Center(child: Text('تعذر تحميل الإشعارات'));
            }

            final data = snapshot.data!;
            final String? emptyText = !data.enabled
                ? 'الإشعارات متوقفة من الإعدادات'
                : data.items.isEmpty
                    ? 'لا توجد إشعارات'
                    : null;

            return RefreshIndicator(
              color: _blue,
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
                          style: const TextStyle(color: Colors.blueGrey),
                        ),
                      ),
                    ),
                  for (final n in data.items) _card(n),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _card(StudentNotification n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: n.isRead ? Colors.white : const Color(0xFFE9EFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E8F0)),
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
                color: _blue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: TextStyle(
                        color: _navy,
                        fontSize: 16,
                        fontWeight:
                            n.isRead ? FontWeight.w500 : FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _date(n.createdAt),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (!n.isRead)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: CircleAvatar(radius: 5, backgroundColor: _blue),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
