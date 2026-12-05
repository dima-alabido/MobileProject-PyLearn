import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'result_screen.dart';

/// شاشة الأسئلة واختيار الإجابة
class QuizScreen extends StatefulWidget {
  final int userId;
  final QuizItem quiz;
  const QuizScreen({super.key, required this.userId, required this.quiz});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _repo = QuizRepository();
  List<QuizQuestion> _questions = [];
  final Map<int, int> _answers = {}; // questionId -> selected option index
  int _current = 0;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _repo.getQuestions(widget.quiz.id).then((q) {
      if (!mounted) return;
      setState(() {
        _questions = q;
        _loading = false;
      });
    });
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final resultId = await _repo.submitAttempt(
      userId: widget.userId,
      quizId: widget.quiz.id,
      questions: _questions,
      answers: _answers,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(resultId: resultId)),
    );
  }

  PreferredSizeWidget _bar() => AppBar(
        title: Text(widget.quiz.title, style: const TextStyle(color: Color(0xFF1D3557), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) return Scaffold(appBar: _bar(), body: const Center(child: CircularProgressIndicator()));
    if (_questions.isEmpty) return Scaffold(appBar: _bar(), body: const Center(child: Text('لا توجد أسئلة')));

    const blue = Color(0xFF3989E8);
    final q = _questions[_current];
    final selected = _answers[q.id];
    final isLast = _current == _questions.length - 1;

    return Scaffold(
      appBar: _bar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: (_current + 1) / _questions.length),
              const SizedBox(height: 8),
              Text('السؤال ${_current + 1} من ${_questions.length}'),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(q.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1D3557))),
                      if (q.codeSnippet.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFF1D3557), borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            q.codeSnippet,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontFamily: 'monospace', color: Colors.white),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      for (int i = 0; i < q.options.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              alignment: AlignmentDirectional.centerStart,
                              padding: const EdgeInsets.all(16),
                              backgroundColor: selected == i ? const Color(0xFFE5F0FF) : Colors.white,
                              side: BorderSide(
                                width: selected == i ? 2 : 1,
                                color: selected == i ? blue : const Color(0xFFB8C4D9),
                              ),
                            ),
                            onPressed: () => setState(() => _answers[q.id] = i),
                            child: Text(q.options[i], style: const TextStyle(color: Color(0xFF1D3557))),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  if (_current > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _current--),
                        child: const Text('السابق'),
                      ),
                    ),
                  if (_current > 0) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: selected == null || _saving
                          ? null
                          : (isLast ? _finish : () => setState(() => _current++)),
                      child: Text(isLast ? 'إنهاء' : 'التالي'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
