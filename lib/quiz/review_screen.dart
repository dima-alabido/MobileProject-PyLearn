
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'مراجعة الإجابات',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: FutureBuilder<List<AnswerReview>>(
        future: _repo.getAttemptReview(resultId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return Center(
              child: CircularProgressIndicator(
                color: colors.primary,
              ),
            );
          }

          if (snap.hasError) {
            return Center(
              child: Text(
                'تعذر تحميل مراجعة الإجابات',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          final items = snap.data ?? [];

          if (items.isEmpty) {
            return Center(
              child: Text(
                'لا توجد إجابات للمراجعة',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final r = items[i];
              final q = r.question;

              return Card(
                color: colors.surface,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: colors.outlineVariant,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            r.isCorrect
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: r.isCorrect
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${i + 1}. ${q.text}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (q.codeSnippet.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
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

                      const SizedBox(height: 10),

                      for (int k = 0; k < q.options.length; k++)
                        _optionRow(context, q, r, k),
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

  Widget _optionRow(
    BuildContext context,
    QuizQuestion q,
    AnswerReview r,
    int k,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isCorrect = k == q.correctIndex;
    final isChosenWrong = k == r.selectedIndex && !isCorrect;

    Color? bg;
    String note = '';

    if (isCorrect) {
      bg = Colors.green.withValues(alpha: 0.18);
      note = r.selectedIndex == k
          ? '  (إجابتك - صحيحة)'
          : '  (الإجابة الصحيحة)';
    } else if (isChosenWrong) {
      bg = Colors.red.withValues(alpha: 0.18);
      note = '  (إجابتك)';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg ?? colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${q.options[k]}$note',
        style: TextStyle(
          color: colors.onSurface,
        ),
      ),
    );
  }
}
