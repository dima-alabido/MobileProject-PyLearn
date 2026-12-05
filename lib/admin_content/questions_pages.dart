import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'content_repository.dart';
import 'models.dart';

const _letters = ['a', 'b', 'c', 'd'];
const _labels = ['الأول', 'الثاني', 'الثالث', 'الرابع'];

class ManageQuestionsPage extends StatefulWidget {
  final Quiz quiz;
  const ManageQuestionsPage({super.key, required this.quiz});

  @override
  State<ManageQuestionsPage> createState() => _ManageQuestionsPageState();
}

class _ManageQuestionsPageState extends State<ManageQuestionsPage> {
  final _repo = ContentRepository();
  late Future<List<Question>> _future = _repo.getQuestions(widget.quiz.id!);

  void _reload() {
    setState(() {
      _future = _repo.getQuestions(widget.quiz.id!);
    });
  }

  Future<void> _openForm([Question? question]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PyScope(child: QuestionFormPage(quizId: widget.quiz.id!, question: question)),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _delete(Question question) async {
    if (!await confirmDelete(context, 'تأكيد حذف هذا السؤال؟')) return;
    if (!mounted) return;
    final ok =
        await runAction(context, () => _repo.deleteQuestion(question));
    if (ok && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.title)),
      body: AsyncList<Question>(
        future: _future,
        emptyText: 'لا توجد أسئلة بعد',
        builder: (items) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final q = items[i];
            final answer = q.options[_letters.indexOf(q.correctOption)];
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(q.text),
                subtitle: Text('الإجابة الصحيحة: $answer'),
                onTap: () => _openForm(q),
                trailing: IconButton(
                  tooltip: 'حذف',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _delete(q),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة سؤال'),
      ),
    );
  }
}

class QuestionFormPage extends StatefulWidget {
  final int quizId;
  final Question? question;
  const QuestionFormPage({super.key, required this.quizId, this.question});

  @override
  State<QuestionFormPage> createState() => _QuestionFormPageState();
}

class _QuestionFormPageState extends State<QuestionFormPage> {
  final _repo = ContentRepository();
  final _formKey = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.question?.text);
  late final _code =
      TextEditingController(text: widget.question?.codeSnippet);
  late final List<TextEditingController> _options = List.generate(
    4,
    (i) => TextEditingController(text: widget.question?.options[i]),
  );
  late String? _correct = widget.question?.correctOption;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    _code.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateOption(int index, String? value) {
    final clean = (value ?? '').trim();
    if (clean.isEmpty) return 'هذا الحقل مطلوب';
    for (var i = 0; i < 4; i++) {
      // Case-sensitive: True and true differ in Python
      if (i != index && _options[i].text.trim() == clean) {
        return 'الخيارات يجب أن تكون مختلفة';
      }
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await runAction(
      context,
      () => _repo.saveQuestion(Question(
        id: widget.question?.id,
        quizId: widget.quizId,
        text: _text.text.trim(),
        codeSnippet: _code.text,
        optionA: _options[0].text.trim(),
        optionB: _options[1].text.trim(),
        optionC: _options[2].text.trim(),
        optionD: _options[3].text.trim(),
        correctOption: _correct!,
      )),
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
          title: Text(widget.question == null ? 'إضافة سؤال' : 'تعديل سؤال')),
      // SingleChildScrollView keeps all fields built so they are validated
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppField(controller: _text, label: 'نص السؤال', lines: 2),
              AppField(
                  controller: _code,
                  label: 'كود مع السؤال (اختياري)',
                  isRequired: false,
                  isCode: true,
                  lines: 3),
              for (var i = 0; i < 4; i++)
                AppField(
                  controller: _options[i],
                  label: 'الخيار ${_labels[i]}',
                  validator: (v) => _validateOption(i, v),
                ),
              DropdownButtonFormField<String>(
                initialValue: _correct,
                decoration:
                    const InputDecoration(labelText: 'الإجابة الصحيحة'),
                items: [
                  for (var i = 0; i < 4; i++)
                    DropdownMenuItem(
                        value: _letters[i],
                        child: Text('الخيار ${_labels[i]}')),
                ],
                onChanged: (v) => _correct = v,
                validator: (v) => v == null ? 'يرجى تحديد الإجابة الصحيحة' : null,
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
