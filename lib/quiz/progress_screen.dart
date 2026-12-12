
import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'result_screen.dart';

/// تقدم الطالبة: الدروس المكتملة، متوسط الدرجات، آخر المحاولات
class ProgressScreen extends StatelessWidget {
  final int userId;

  ProgressScreen({super.key, required this.userId});

  final _repo = QuizRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تقدمي',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        iconTheme: IconThemeData(color: colors.onSurface),
        elevation: 0,
      ),
      body: FutureBuilder<ProgressSummary>(
        future: _repo.getProgress(userId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError || snap.data == null) {
            return Center(
              child: Text(
                'تعذر تحميل التقدم',
                style: theme.textTheme.bodyLarge,
              ),
            );
          }

          final p = snap.data!;
          final ratio = p.totalLessons == 0
              ? 0.0
              : p.completedLessons / p.totalLessons;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _card(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الدروس المكتملة: ${p.completedLessons} من ${p.totalLessons}',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                    ),
                  ],
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: _stat(
                      context,
                      '${p.averagePercent.toStringAsFixed(0)}%',
                      'متوسط الدرجات',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _stat(
                      context,
                      '${p.attemptsCount}',
                      'عدد المحاولات',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                'آخر المحاولات',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              if (p.recentAttempts.isEmpty)
                Text(
                  'لم تقومي بأي اختبار بعد',
                  style: theme.textTheme.bodyMedium,
                ),

              for (final a in p.recentAttempts)
                _card(
                  context,
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      a.quizTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      a.takenAt.length >= 10
                          ? a.takenAt.substring(0, 10)
                          : a.takenAt,
                    ),
                    trailing: Text(
                      '${a.score}/${a.total}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultScreen(resultId: a.id),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, Widget child) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    final theme = Theme.of(context);

    return _card(
      context,
      Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
