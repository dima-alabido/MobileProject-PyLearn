import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'content_repository.dart';
import 'models.dart';
import 'notification_page.dart';
import 'questions_pages.dart';

class ManageQuizzesPage extends StatefulWidget {
  /// True when shown as a tab inside the admin dashboard.
  final bool embedded;
  const ManageQuizzesPage({super.key, this.embedded = false});

  @override
  State<ManageQuizzesPage> createState() => _ManageQuizzesPageState();
}

class _ManageQuizzesPageState extends State<ManageQuizzesPage> {
  final _repo = ContentRepository();
  late Future<List<Quiz>> _future = _repo.getQuizzes();
  String _search = '';
  bool? _published;

  void _reload() {
    setState(() {
      _future = _repo.getQuizzes();
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PyScope(child: page)));
    if (mounted) _reload();
  }

  Future<void> _togglePublish(Quiz quiz) async {
    final publish = !quiz.isPublished;
    var notified = false;
    final ok = await runAction(context, () async {
      notified = await _repo.setQuizPublished(quiz.id!, publish);
    });
    if (!ok || !mounted) return;
    _reload();
    if (publish) {
      showMessage(
          context, notified ? 'تم النشر وإرسال إشعار للطلاب' : 'تم النشر');
    }
  }

  Future<void> _delete(Quiz quiz) async {
    final confirmed = await confirmDelete(context,
        'حذف "${quiz.title}" سيحذف أسئلته ونتائجه. هل المتابعة مؤكدة؟');
    if (!confirmed || !mounted) return;
    final ok = await runAction(context, () => _repo.deleteQuiz(quiz.id!));
    if (ok && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded ? null : const PyHeader(),
      body: Column(
        children: [
          const PageTitle('إدارة الاختبارات'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => _open(const NotificationsPage()),
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('سجل الإشعارات'),
              ),
            ),
          ),
          SearchBox(
            hint: 'بحث عن اختبار...',
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          ),
          StatusFilter(
            value: _published,
            onChanged: (v) => setState(() => _published = v),
          ),
          Expanded(
            child: AsyncList<Quiz>(
        future: _future,
        emptyText: 'لا توجد اختبارات',
        builder: (all) {
          final items = all
              .where((q) =>
                  q.title.toLowerCase().contains(_search) &&
                  (_published == null || q.isPublished == _published))
              .toList();
          if (items.isEmpty) return const Center(child: Text('لا توجد نتائج'));
          return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final quiz = items[i];
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF1ECFB),
                  child: Icon(Icons.quiz_outlined, color: pyPurple),
                ),
                title: Text(quiz.title,
                    style: const TextStyle(
                        color: pyNavy, fontWeight: FontWeight.bold)),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${quiz.lessonTitle} • الأسئلة: ${quiz.questionCount}'),
                    StatusChip(published: quiz.isPublished),
                  ],
                ),
                onTap: () => _open(ManageQuestionsPage(quiz: quiz)),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'questions') {
                      _open(ManageQuestionsPage(quiz: quiz));
                    }
                    if (value == 'edit') _open(QuizFormPage(quiz: quiz));
                    if (value == 'publish') _togglePublish(quiz);
                    if (value == 'delete') _delete(quiz);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'questions', child: Text('الأسئلة')),
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                    PopupMenuItem(
                      value: 'publish',
                      child: Text(quiz.isPublished ? 'إلغاء النشر' : 'نشر'),
                    ),
                    const PopupMenuItem(value: 'delete', child: Text('حذف')),
                  ],
                ),
              ),
            );
          },
        );
        },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const QuizFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('إضافة اختبار'),
      ),
    );
  }
}

class QuizFormPage extends StatefulWidget {
  final Quiz? quiz;
  const QuizFormPage({super.key, this.quiz});

  @override
  State<QuizFormPage> createState() => _QuizFormPageState();
}

class _QuizFormPageState extends State<QuizFormPage> {
  final _repo = ContentRepository();
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.quiz?.title);
  late final Future<List<Lesson>> _lessons = _repo.getLessons();
  late int? _lessonId = widget.quiz?.lessonId;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await runAction(
      context,
      () => _repo.saveQuiz(
        id: widget.quiz?.id,
        lessonId: _lessonId!,
        title: _title.text,
      ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.quiz == null ? 'إضافة اختبار' : 'تعديل اختبار')),
      body: AsyncList<Lesson>(
        future: _lessons,
        emptyText: 'يجب إضافة درس أولاً',
        builder: (lessons) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppField(controller: _title, label: 'عنوان الاختبار'),
              DropdownButtonFormField<int>(
                initialValue: _lessonId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'الدرس المرتبط'),
                items: [
                  for (final l in lessons)
                    DropdownMenuItem(
                      value: l.id,
                      child: Text(l.title, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => _lessonId = v,
                validator: (v) => v == null ? 'يرجى اختيار درس' : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
