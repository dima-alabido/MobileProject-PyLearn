class LessonCategory {
  final int id;
  final String name;
  final int lessonCount;

  const LessonCategory({required this.id, required this.name, this.lessonCount = 0});

  factory LessonCategory.fromMap(Map<String, Object?> m) => LessonCategory(
        id: m['id'] as int,
        name: m['name'] as String,
        lessonCount: (m['lesson_count'] as int?) ?? 0,
      );
}

class Lesson {
  final int? id; // null means a new lesson
  final int categoryId;
  final String title;
  final String content;
  final String codeExample;
  final String codeOutput;
  final int sortOrder;
  final bool isPublished;
  final String categoryName;

  const Lesson({
    this.id,
    required this.categoryId,
    required this.title,
    required this.content,
    this.codeExample = '',
    this.codeOutput = '',
    this.sortOrder = 0,
    this.isPublished = false,
    this.categoryName = '',
  });

  factory Lesson.fromMap(Map<String, Object?> m) => Lesson(
        id: m['id'] as int,
        categoryId: m['category_id'] as int,
        title: m['title'] as String,
        content: m['content'] as String,
        codeExample: (m['code_example'] as String?) ?? '',
        codeOutput: (m['code_output'] as String?) ?? '',
        sortOrder: m['sort_order'] as int,
        isPublished: m['is_published'] == 1,
        categoryName: (m['category_name'] as String?) ?? '',
      );

  // Publish status is changed only by the publish method.
  Map<String, Object?> toMap() => {
        'category_id': categoryId,
        'title': title,
        'content': content,
        'code_example': codeExample,
        'code_output': codeOutput,
        'sort_order': sortOrder,
      };
}

class Quiz {
  final int? id;
  final int lessonId;
  final String title;
  final bool isPublished;
  final String lessonTitle;
  final int questionCount;

  const Quiz({
    this.id,
    required this.lessonId,
    required this.title,
    this.isPublished = false,
    this.lessonTitle = '',
    this.questionCount = 0,
  });

  factory Quiz.fromMap(Map<String, Object?> m) => Quiz(
        id: m['id'] as int,
        lessonId: m['lesson_id'] as int,
        title: m['title'] as String,
        isPublished: m['is_published'] == 1,
        lessonTitle: (m['lesson_title'] as String?) ?? '',
        questionCount: (m['question_count'] as int?) ?? 0,
      );
}

class Question {
  final int? id;
  final int quizId;
  final String text;
  final String codeSnippet;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;

  const Question({
    this.id,
    required this.quizId,
    required this.text,
    this.codeSnippet = '',
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
  });

  List<String> get options => [optionA, optionB, optionC, optionD];

  factory Question.fromMap(Map<String, Object?> m) => Question(
        id: m['id'] as int,
        quizId: m['quiz_id'] as int,
        text: m['question_text'] as String,
        codeSnippet: (m['code_snippet'] as String?) ?? '',
        optionA: m['option_a'] as String,
        optionB: m['option_b'] as String,
        optionC: m['option_c'] as String,
        optionD: m['option_d'] as String,
        correctOption: m['correct_option'] as String,
      );

  Map<String, Object?> toMap() => {
        'quiz_id': quizId,
        'question_text': text,
        'code_snippet': codeSnippet,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'correct_option': correctOption,
      };
}
