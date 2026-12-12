
import 'package:material_ui/material_ui.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'quiz_screen.dart';

/// شاشة اختيار الاختبار
class QuizListScreen extends StatefulWidget {
  final int userId;

  const QuizListScreen({super.key, required this.userId});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final _repo = QuizRepository();
  late Future<List<QuizItem>> _quizzes;

  @override
  void initState() {
    super.initState();
    _quizzes = _repo.getPublishedQuizzes();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'الاختبارات',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: FutureBuilder<List<QuizItem>>(
        future: _quizzes,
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
                'تعذر تحميل الاختبارات',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          final list = snap.data ?? [];

          if (list.isEmpty) {
            return Center(
              child: Text(
                'لا توجد اختبارات حالياً',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final q = list[i];

              return Card(
                color: colors.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: colors.outlineVariant,
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.quiz_outlined,
                    color: colors.primary,
                  ),
                  title: Text(
                    q.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    '${q.questionCount} أسئلة',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  onTap: q.questionCount == 0
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizScreen(
                                userId: widget.userId,
                                quiz: q,
                              ),
                            ),
                          ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
