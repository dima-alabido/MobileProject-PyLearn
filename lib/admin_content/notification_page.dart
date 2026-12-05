import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'content_repository.dart';

/// Notifications are sent automatically on publishing. Here they can be
/// reviewed and deleted.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _repo = ContentRepository();
  late Future<List<Map<String, Object?>>> _future =
      _repo.getSentNotifications();

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context, 'تأكيد حذف هذا الإشعار؟')) return;
    if (!mounted) return;
    final ok = await runAction(context, () => _repo.deleteNotification(id));
    if (ok && mounted) {
      setState(() {
        _future = _repo.getSentNotifications();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PyHeader(),
      body: Column(
        children: [
          const PageTitle('سجل الإشعارات'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'يُرسل الإشعار تلقائياً عند نشر درس أو اختبار جديد',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: AsyncList<Map<String, Object?>>(
              future: _future,
              emptyText: 'لا توجد إشعارات',
              builder: (items) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final n = items[i];
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      title: Text(n['title'] as String),
                      subtitle: Text(n['body'] as String),
                      trailing: IconButton(
                        tooltip: 'حذف',
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _delete(n['id'] as int),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
