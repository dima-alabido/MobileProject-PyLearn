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
    return Scaffold(
      appBar: AppBar(
        title: const Text('تقدمي', style: TextStyle(color: Color(0xFF1D3557), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
      ),
      body: FutureBuilder<ProgressSummary>(
        future: _repo.getProgress(userId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('تعذر تحميل التقدم'));
          }
          final p = snap.data!;
          final ratio = p.totalLessons == 0 ? 0.0 : p.completedLessons / p.totalLessons;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _card(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الدروس المكتملة: ${p.completedLessons} من ${p.totalLessons}'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: ratio, minHeight: 10),
                ],
              )),
              Row(
                children: [
                  Expanded(child: _stat(context, '${p.averagePercent.toStringAsFixed(0)}%', 'متوسط الدرجات')),
                  const SizedBox(width: 8),
                  Expanded(child: _stat(context, '${p.attemptsCount}', 'عدد المحاولات')),
                ],
              ),
              const SizedBox(height: 16),
              Text('آخر المحاولات', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (p.recentAttempts.isEmpty) const Text('لم تقومي بأي اختبار بعد'),
              for (final a in p.recentAttempts)
                _card(
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(a.quizTitle),
                    subtitle: Text(a.takenAt.length >= 10 ? a.takenAt.substring(0, 10) : a.takenAt),
                    trailing: Text('${a.score}/${a.total}'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ResultScreen(resultId: a.id)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(Widget child) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE8EDF4)),
        ),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      );

  Widget _stat(BuildContext context, String value, String label) => _card(
        Column(children: [
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          Text(label),
        ]),
      );
}
