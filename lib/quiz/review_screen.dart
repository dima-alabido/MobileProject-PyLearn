import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';

/// مراجعة الإجابات الصحيحة والخاطئة
class ReviewScreen extends StatelessWidget {
  final int resultId;
  ReviewScreen({super.key, required this.resultId});

  final _repo = QuizRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الإجابات', style: TextStyle(color: Color(0xFF1D3557), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
      ),
      body: FutureBuilder<List<AnswerReview>>(
        future: _repo.getAttemptReview(resultId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final r = items[i];
              final q = r.question;
              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE8EDF4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(r.isCorrect ? Icons.check_circle : Icons.cancel,
                              color: r.isCorrect ? Colors.green : Colors.red),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${i + 1}. ${q.text}', style: Theme.of(context).textTheme.titleSmall)),
                        ],
                      ),
                      if (q.codeSnippet.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFF1D3557), borderRadius: BorderRadius.circular(8)),
                          child: Text(q.codeSnippet,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(fontFamily: 'monospace', color: Colors.white)),
                        ),
                      ],
                      const SizedBox(height: 10),
                      for (int k = 0; k < q.options.length; k++) _optionRow(q, r, k),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _optionRow(QuizQuestion q, AnswerReview r, int k) {
    final isCorrect = k == q.correctIndex;
    final isChosenWrong = k == r.selectedIndex && !isCorrect;
    Color? bg;
    String note = '';
    if (isCorrect) {
      bg = Colors.green.withValues(alpha: 0.18);
      note = r.selectedIndex == k ? '  (إجابتك - صحيحة)' : '  (الإجابة الصحيحة)';
    } else if (isChosenWrong) {
      bg = Colors.red.withValues(alpha: 0.18);
      note = '  (إجابتك)';
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text('${q.options[k]}$note'),
    );
  }
}
