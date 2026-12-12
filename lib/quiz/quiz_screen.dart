
import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'result_screen.dart';

/// شاشة الأسئلة واختيار الإجابة
class QuizScreen extends StatefulWidget {
  final int userId;
  final QuizItem quiz;

  const QuizScreen({
    super.key,
    required this.userId,
    required this.quiz,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _repo = QuizRepository();

  List<QuizQuestion> _questions = [];
  final Map<int, int> _answers = {};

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

    try {
      final resultId = await _repo.submitAttempt(
        userId: widget.userId,
        quizId: widget.quiz.id,
        questions: _questions,
        answers: _answers,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(resultId: resultId),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء حفظ نتيجة الاختبار'),
        ),
      );
    }
  }

  PreferredSizeWidget _bar() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      title: Text(
        widget.quiz.title,
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      foregroundColor: colors.onSurface,
      elevation: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_loading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: _bar(),
        body: Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: _bar(),
        body: Center(
          child: Text(
            'لا توجد أسئلة',
            style: TextStyle(color: colors.onSurface),
          ),
        ),
      );
    }

    final q = _questions[_current];
    final selected = _answers[q.id];
    final isLast = _current == _questions.length - 1;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _bar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_current + 1) / _questions.length,
                color: colors.primary,
                backgroundColor: colors.surfaceContainerHighest,
              ),
              const SizedBox(height: 8),

              Text(
                'السؤال ${_current + 1} من ${_questions.length}',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        q.text,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),

                      if (q.codeSnippet.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: colors.outlineVariant,
                            ),
                          ),
                          child: Text(
                            q.codeSnippet,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              color: colors.onSurface,
                            ),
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
                              backgroundColor: selected == i
                                  ? colors.primaryContainer
                                  : colors.surface,
                              foregroundColor: selected == i
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                              side: BorderSide(
                                width: selected == i ? 2 : 1,
                                color: selected == i
                                    ? colors.primary
                                    : colors.outlineVariant,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _answers[q.id] = i;
                              });
                            },
                            child: Text(
                              q.options[i],
                              style: TextStyle(
                                color: selected == i
                                    ? colors.onPrimaryContainer
                                    : colors.onSurface,
                              ),
                            ),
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
                        onPressed: _saving
                            ? null
                            : () => setState(() => _current--),
                        child: const Text('السابق'),
                      ),
                    ),

                  if (_current > 0) const SizedBox(width: 12),

                  Expanded(
                    child: FilledButton(
                      onPressed: selected == null || _saving
                          ? null
                          : (isLast
                              ? _finish
                              : () => setState(() => _current++)),
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(isLast ? 'إنهاء' : 'التالي'),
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
