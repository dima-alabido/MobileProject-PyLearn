import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'review_screen.dart';

/// شاشة نتيجة الاختبار
class ResultScreen extends StatelessWidget {
  final int resultId;
  ResultScreen({super.key, required this.resultId});

  final _repo = QuizRepository();

  String _message(double p) {
    if (p >= 80) return 'ممتاز! أحسنتِ';
    if (p >= 50) return 'جيد، تابعي المراجعة';
    return 'حاولي مرة أخرى بعد مراجعة الدرس';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('النتيجة', style: TextStyle(color: Color(0xFF1D3557), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
      ),
      body: FutureBuilder<Attempt?>(
        future: _repo.getAttempt(resultId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final a = snap.data;
          if (a == null) return const Center(child: Text('تعذر تحميل النتيجة'));
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(a.quizTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    width: 160,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(value: a.total == 0 ? 0 : a.score / a.total, strokeWidth: 12),
                        ),
                        Text('${a.score}/${a.total}', style: Theme.of(context).textTheme.headlineLarge),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('${a.percent.toStringAsFixed(0)}%',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(_message(a.percent), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReviewScreen(resultId: resultId)),
                  ),
                  child: const Text('مراجعة الإجابات'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('رجوع'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
