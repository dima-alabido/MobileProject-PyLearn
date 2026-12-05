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
    return Scaffold(
      appBar: AppBar(
        title: const Text('الاختبارات', style: TextStyle(color: Color(0xFF1D3557), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
      ),
      body: FutureBuilder<List<QuizItem>>(
        future: _quizzes,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return const Center(child: Text('تعذر تحميل الاختبارات'));
          final list = snap.data ?? [];
          if (list.isEmpty) return const Center(child: Text('لا توجد اختبارات حالياً'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final q = list[i];
              return Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE8EDF4)),
                ),
                child: ListTile(
                  leading: const Icon(Icons.quiz_outlined, color: Color(0xFF3989E8)),
                  title: Text(q.title, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1D3557))),
                  subtitle: Text('${q.questionCount} أسئلة'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: q.questionCount == 0
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => QuizScreen(userId: widget.userId, quiz: q)),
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
