// نماذج بيانات جزء الاختبارات والنتائج والتقدم (ديما)

class QuizItem {
  final int id;
  final int lessonId;
  final String title;
  final int questionCount;

  QuizItem({required this.id, required this.lessonId, required this.title, this.questionCount = 0});

  factory QuizItem.fromMap(Map<String, Object?> m) => QuizItem(
        id: m['id'] as int,
        lessonId: m['lesson_id'] as int,
        title: m['title'] as String,
        questionCount: (m['question_count'] as int?) ?? 0,
      );
}

class QuizQuestion {
  static const letters = ['a', 'b', 'c', 'd'];

  final int id;
  final int quizId;
  final String text;
  final String codeSnippet;
  final List<String> options;
  final int correctIndex;

  QuizQuestion({
    required this.id,
    required this.quizId,
    required this.text,
    required this.codeSnippet,
    required this.options,
    required this.correctIndex,
  });

  factory QuizQuestion.fromMap(Map<String, Object?> m) => QuizQuestion(
        id: m['id'] as int,
        quizId: m['quiz_id'] as int,
        text: m['question_text'] as String,
        codeSnippet: (m['code_snippet'] as String?) ?? '',
        options: [
          m['option_a'] as String,
          m['option_b'] as String,
          m['option_c'] as String,
          m['option_d'] as String,
        ],
        correctIndex: letters.indexOf(m['correct_option'] as String),
      );
}

class Attempt {
  final int id;
  final int userId;
  final int quizId;
  final String quizTitle;
  final int score;
  final int total;
  final String takenAt;

  Attempt({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.quizTitle,
    required this.score,
    required this.total,
    required this.takenAt,
  });

  double get percent => total == 0 ? 0 : score * 100 / total;

  factory Attempt.fromMap(Map<String, Object?> m) => Attempt(
        id: m['id'] as int,
        userId: m['user_id'] as int,
        quizId: m['quiz_id'] as int,
        quizTitle: (m['title'] as String?) ?? '',
        score: m['score'] as int,
        total: m['total'] as int,
        takenAt: m['taken_at'] as String,
      );
}

/// سؤال مع الإجابة اللي اختارتها الطالبة (للمراجعة)
class AnswerReview {
  final QuizQuestion question;
  final int selectedIndex; // -1 = بدون إجابة
  bool get isCorrect => selectedIndex == question.correctIndex;

  AnswerReview({required this.question, required this.selectedIndex});
}

class ProgressSummary {
  final int completedLessons;
  final int totalLessons;
  final int attemptsCount;
  final double averagePercent;
  final List<Attempt> recentAttempts;

  ProgressSummary({
    required this.completedLessons,
    required this.totalLessons,
    required this.attemptsCount,
    required this.averagePercent,
    required this.recentAttempts,
  });
}
