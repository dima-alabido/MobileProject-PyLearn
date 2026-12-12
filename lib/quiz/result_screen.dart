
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'النتيجة',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: FutureBuilder<Attempt?>(
        future: _repo.getAttempt(resultId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return Center(
              child: CircularProgressIndicator(
                color: colors.primary,
              ),
            );
          }

          if (snap.hasError || snap.data == null) {
            return Center(
              child: Text(
                'تعذر تحميل النتيجة',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          final a = snap.data!;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  a.quizTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 24),

                Center(
                  child: SizedBox(
                    width: 160,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: a.total == 0
                                ? 0
                                : a.score / a.total,
                            strokeWidth: 12,
                            color: colors.primary,
                            backgroundColor:
                                colors.surfaceContainerHighest,
                          ),
                        ),
                        Text(
                          '${a.score}/${a.total}',
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  '${a.percent.toStringAsFixed(0)}%',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _message(a.percent),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 32),

                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewScreen(
                        resultId: resultId,
                      ),
                    ),
                  ),
                  child: const Text('مراجعة الإجابات'),
                ),

                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.outline),
                  ),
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
