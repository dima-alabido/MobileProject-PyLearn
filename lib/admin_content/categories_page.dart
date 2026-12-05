import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'content_repository.dart';
import 'models.dart';

class ManageCategoriesPage extends StatefulWidget {
  const ManageCategoriesPage({super.key});

  @override
  State<ManageCategoriesPage> createState() => _ManageCategoriesPageState();
}

class _ManageCategoriesPageState extends State<ManageCategoriesPage> {
  final _repo = ContentRepository();
  late Future<List<LessonCategory>> _future = _repo.getCategories();

  void _reload() {
    setState(() {
      _future = _repo.getCategories();
    });
  }

  Future<void> _edit([LessonCategory? category]) async {
    var typed = category?.name ?? '';
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(category == null ? 'تصنيف جديد' : 'تعديل التصنيف'),
        content: TextFormField(
          initialValue: typed,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'اسم التصنيف'),
          onChanged: (value) => typed = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, typed),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (name == null || !mounted) return;
    final ok = await runAction(
        context, () => _repo.saveCategory(name, id: category?.id));
    if (ok && mounted) _reload();
  }

  Future<void> _delete(LessonCategory category) async {
    if (!await confirmDelete(context, 'حذف التصنيف "${category.name}"؟')) return;
    if (!mounted) return;
    final ok =
        await runAction(context, () => _repo.deleteCategory(category.id));
    if (ok && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PyHeader(),
      body: Column(
        children: [
          const PageTitle('إدارة التصنيفات'),
          Expanded(
            child: AsyncList<LessonCategory>(
        future: _future,
        emptyText: 'لا توجد تصنيفات',
        builder: (items) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: items.length,
          itemBuilder: (context, i) => Card(
            color: Colors.white,
            child: ListTile(
              title: Text(items[i].name),
              subtitle: Text('عدد الدروس: ${items[i].lessonCount}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: const Icon(Icons.edit_outlined, color: pyBlue),
                    onPressed: () => _edit(items[i]),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _delete(items[i]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة تصنيف'),
      ),
    );
  }
}
