
import 'package:material_ui/material_ui.dart';

import '../admin_content/content_repository.dart';
import '../admin_content/models.dart';

class StudentProgressPage extends StatefulWidget {
  final Map<String, Object?> user;
  final ValueChanged<Lesson> onLessonTap;

  const StudentProgressPage({
    super.key,
    required this.user,
    required this.onLessonTap,
  });

  @override
  State<StudentProgressPage> createState() =>
      _StudentProgressPageState();
}

class _StudentProgressPageState extends State<StudentProgressPage> {
  final ContentRepository _repo = ContentRepository();

  late Future<List<Lesson>> _completedLessonsFuture;

  int get _userId {
    final id = widget.user['id'];
    return id is int ? id : int.parse(id.toString());
  }

  @override
  void initState() {
    super.initState();
    _loadCompletedLessons();
  }

  void _loadCompletedLessons() {
    _completedLessonsFuture = _getCompletedLessons();
  }

  Future<List<Lesson>> _getCompletedLessons() async {
    final completedIds = await _repo.getCompletedLessonIds(_userId);
    final allLessons = await _repo.getStudentLessons();

    return allLessons
        .where((lesson) =>
            lesson.id != null && completedIds.contains(lesson.id))
        .toList();
  }

  Future<void> _refresh() async {
    setState(_loadCompletedLessons);
    await _completedLessonsFuture;
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);
    const background = Color(0xFFF4F5FC);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: navy),
          title: const Text(
            'الدروس المكتملة',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: SafeArea(
          child: FutureBuilder<List<Lesson>>(
            future: _completedLessonsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: blue),
                );
              }

              if (snapshot.hasError) {
                return _buildMessage(
                  icon: Icons.error_outline_rounded,
                  title: 'حدث خطأ أثناء تحميل الدروس',
                  subtitle: 'يرجى المحاولة مرة أخرى.',
                  showRetry: true,
                );
              }

              final lessons = snapshot.data ?? [];

              if (lessons.isEmpty) {
                return RefreshIndicator(
                  color: blue,
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.22,
                      ),
                      const Icon(
                        Icons.menu_book_rounded,
                        size: 65,
                        color: Color(0xFF3989E8),
                      ),
                      const SizedBox(height: 22),
                      const Center(
                        child: Text(
                          'لا توجد دروس مكتملة بعد',
                          style: TextStyle(
                            color: navy,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          'ستظهر هنا الدروس التي تنتهي من تعلمها',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Center(
                        child: Text(
                          'ابدأ التعلم وأكمل دروسك الأولى!',
                          style: TextStyle(
                            color: blue,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                color: blue,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Progress header
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF244BA8),
                            Color(0xFF3869DB),
                          ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.17),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'إنجازاتك التعليمية',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'أكملت ${lessons.length} ${lessons.length == 1 ? 'درس' : 'دروس'} بنجاح',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'الدروس التي أكملتها',
                      style: TextStyle(
                        color: navy,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ...lessons.map(_buildLessonCard),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLessonCard(Lesson lesson) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => widget.onLessonTap(lesson),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5EC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF278052),
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      lesson.categoryName.isEmpty
                          ? 'درس Python'
                          : lesson.categoryName,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: blue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRetry = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 58,
              color: const Color(0xFF3989E8),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D3557),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.blueGrey,
              ),
            ),
            if (showRetry) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(_loadCompletedLessons);
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
