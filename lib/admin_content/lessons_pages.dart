import 'package:material_ui/material_ui.dart';

import 'categories_page.dart';
import 'common.dart';
import 'content_repository.dart';
import 'models.dart';
import 'notification_page.dart';

class ManageLessonsPage extends StatefulWidget {
  /// True when shown as a tab inside the admin dashboard (no header).
  final bool embedded;
  const ManageLessonsPage({super.key, this.embedded = false});

  @override
  State<ManageLessonsPage> createState() => _ManageLessonsPageState();
}

class _ManageLessonsPageState extends State<ManageLessonsPage> {
  final _repo = ContentRepository();
  late Future<List<Lesson>> _future = _repo.getLessons();
  String _search = '';
  bool? _published;

  void _reload() {
    setState(() {
      _future = _repo.getLessons();
    });
  }

  Future<void> _openForm([Lesson? lesson]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => PyScope(child: LessonFormPage(lesson: lesson))));
    if (mounted) _reload();
  }

  Future<void> _togglePublish(Lesson lesson) async {
    final publish = !lesson.isPublished;
    var notified = false;
    final ok = await runAction(context, () async {
      notified = await _repo.setLessonPublished(lesson.id!, publish);
    });
    if (!ok || !mounted) return;
    _reload();
    if (publish) {
      showMessage(
          context, notified ? 'تم النشر وإرسال إشعار للطلاب' : 'تم النشر');
    }
  }

  Future<void> _delete(Lesson lesson) async {
    final confirmed = await confirmDelete(
        context,
        'حذف "${lesson.title}" سيحذف اختباراته ونتائجها وسجلات التقدم فيه. '
        'يمكن إلغاء النشر بدلاً من الحذف.');
    if (!confirmed || !mounted) return;
    final ok = await runAction(context, () => _repo.deleteLesson(lesson.id!));
    if (ok && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded ? null : const PyHeader(),
      body: Column(
        children: [
          const PageTitle('إدارة الدروس'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PyScope(child: const ManageCategoriesPage())));
                      if (mounted) _reload();
                    },
                    icon: const Icon(Icons.category_outlined),
                    label: const Text('إدارة التصنيفات'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => PyScope(child: const NotificationsPage()))),
                    icon: const Icon(Icons.notifications_outlined),
                    label: const Text('سجل الإشعارات'),
                  ),
                ],
              ),
            ),
          ),
          SearchBox(
            hint: 'بحث عن درس...',
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          ),
          StatusFilter(
            value: _published,
            onChanged: (v) => setState(() => _published = v),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AsyncList<Lesson>(
              future: _future,
              emptyText: 'لا توجد دروس',
              builder: (all) {
                final items = all
                    .where((l) =>
                        l.title.toLowerCase().contains(_search) &&
                        (_published == null || l.isPublished == _published))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _card(items[i]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة درس'),
      ),
    );
  }

  Widget _card(Lesson lesson) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE5F4F0),
          child: Icon(Icons.menu_book, color: pyGreen),
        ),
        title: Text(lesson.title,
            style: const TextStyle(color: pyNavy, fontWeight: FontWeight.bold)),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.categoryName),
            StatusChip(published: lesson.isPublished),
          ],
        ),
        onTap: () => _openForm(lesson),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _openForm(lesson);
            if (value == 'publish') _togglePublish(lesson);
            if (value == 'delete') _delete(lesson);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('تعديل')),
            PopupMenuItem(
              value: 'publish',
              child: Text(lesson.isPublished ? 'إلغاء النشر' : 'نشر'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('حذف')),
          ],
        ),
      ),
    );
  }
}

class LessonFormPage extends StatefulWidget {
  final Lesson? lesson;
  const LessonFormPage({super.key, this.lesson});

  @override
  State<LessonFormPage> createState() => _LessonFormPageState();
}

class _LessonFormPageState extends State<LessonFormPage> {
  final _repo = ContentRepository();
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.lesson?.title);
  late final _content = TextEditingController(text: widget.lesson?.content);
  late final _code = TextEditingController(text: widget.lesson?.codeExample);
  late final _output = TextEditingController(text: widget.lesson?.codeOutput);
  late final _order = TextEditingController(
      text: (widget.lesson?.sortOrder ?? 0).toString());
  late Future<List<LessonCategory>> _categories = _repo.getCategories();
  late int? _categoryId = widget.lesson?.categoryId;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _content, _code, _output, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await runAction(
      context,
      () => _repo.saveLesson(Lesson(
        id: widget.lesson?.id,
        categoryId: _categoryId!,
        title: _title.text.trim(),
        content: _content.text.trim(),
        // Code is not trimmed, to keep its indentation
        codeExample: _code.text,
        codeOutput: _output.text,
        sortOrder: int.parse(_order.text.trim()),
      )),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _manageCategories() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => PyScope(child: const ManageCategoriesPage())));
    if (!mounted) return;
    setState(() {
      _categories = _repo.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.lesson == null ? 'إضافة درس' : 'تعديل درس')),
      body: AsyncList<LessonCategory>(
        future: _categories,
        emptyText: 'لا توجد تصنيفات. يجب إضافة تصنيف أولاً',
        builder: (categories) => Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppField(controller: _title, label: 'عنوان الدرس'),
                DropdownButtonFormField<int>(
                  initialValue: categories.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => _categoryId = v,
                  validator: (v) => v == null ? 'يرجى اختيار تصنيف' : null,
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: _manageCategories,
                    child: const Text('إدارة التصنيفات'),
                  ),
                ),
                AppField(controller: _content, label: 'شرح الدرس', lines: 5),
                AppField(
                    controller: _code,
                    label: 'مثال كود بايثون (اختياري)',
                    isRequired: false,
                    isCode: true,
                    lines: 4),
                AppField(
                    controller: _output,
                    label: 'ناتج الكود (اختياري)',
                    isRequired: false,
                    isCode: true,
                    lines: 2),
                AppField(
                  controller: _order,
                  label: 'ترتيب الدرس',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return (n == null || n < 0) ? 'يرجى إدخال رقم صحيح' : null;
                  },
                ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('حفظ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
