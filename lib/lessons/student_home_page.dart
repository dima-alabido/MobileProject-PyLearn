
import 'package:material_ui/material_ui.dart';

import '../auth/profile_page.dart';
import '../notifications/student_notifications_page.dart';
import '../admin_content/content_repository.dart';
import '../admin_content/models.dart';
import 'student_categories_page.dart';
import 'student_lessons_page.dart';
import 'student_lesson_details_page.dart';
import 'student_favorites_page.dart';
import 'student_progress_page.dart';
import '../quiz/quiz_list_screen.dart';
import '../quiz/progress_screen.dart';

class StudentHomePage extends StatefulWidget {
  final Map<String, Object?> user;

  const StudentHomePage({
    super.key,
    required this.user,
  });

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  final ContentRepository _repo = ContentRepository();

  late Future<_DashboardData> _dashboardFuture;

  int get _userId {
    final value = widget.user['id'];
    return value is int ? value : int.parse(value.toString());
  }

  String get _studentName =>
      widget.user['name']?.toString() ?? 'طالب';

  String get _studentInitial =>
      _studentName.isNotEmpty ? _studentName[0].toUpperCase() : 'ط';

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<_DashboardData> _loadDashboard() async {
    final results = await Future.wait([
      _repo.getStudentCategories(),
      _repo.getStudentLessons(),
      _repo.getCompletedLessonIds(_userId),
    ]);

    final categories = results[0] as List<LessonCategory>;
    final lessons = results[1] as List<Lesson>;
    final completedIds = results[2] as Set<int>;

    final lessonIds = lessons.map((lesson) => lesson.id!).toSet();
    final completedCount =
        completedIds.intersection(lessonIds).length;

    return _DashboardData(
      categories: categories,
      lessonCount: lessons.length,
      completedCount: completedCount,
    );
  }

  Future<void> _refreshDashboard() async {
    if (!mounted) return;

    setState(() {
      _dashboardFuture = _loadDashboard();
    });

    await _dashboardFuture;
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(user: widget.user),
      ),
    );
  }

  Future<void> _openCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentCategoriesPage(
          onCategoryTap: _openLessons,
        ),
      ),
    );

    await _refreshDashboard();
  }

  Future<void> _openLessons(LessonCategory category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentLessonsPage(
          category: category,
          onLessonTap: _openLessonDetails,
        ),
      ),
    );

    await _refreshDashboard();
  }

  Future<void> _openLessonDetails(Lesson lesson) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentLessonDetailsPage(
          lesson: lesson,
          user: widget.user,
        ),
      ),
    );

    await _refreshDashboard();
  }

  Future<void> _openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentFavoritesPage(
          user: widget.user,
          onLessonTap: _openLessonDetails,
        ),
      ),
    );

    await _refreshDashboard();
  }

  Future<void> _openCompletedLessons() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentProgressPage(
          user: widget.user,
          onLessonTap: _openLessonDetails,
        ),
      ),
    );

    await _refreshDashboard();
  }

  Future<void> _openQuizzes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuizListScreen(userId: _userId)),
    );

    await _refreshDashboard();
  }

  Future<void> _openQuizProgress() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProgressScreen(userId: _userId)),
    );
  }

  void _onNavigationTap(int index) {
    switch (index) {
      case 1:
        _openCategories();
        break;
      case 2:
        _openFavorites();
        break;
      case 3:
        _openProfile();
        break;
    }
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
        body: FutureBuilder<_DashboardData>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: blue),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    const Text('حدث خطأ أثناء تحميل الصفحة'),
                    TextButton(
                      onPressed: _refreshDashboard,
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            final data = snapshot.data!;

            final progress = data.lessonCount == 0
                ? 0.0
                : data.completedCount / data.lessonCount;

            final percentage = (progress * 100).round();

            return Stack(
              children: [
                // Blue gradient header
                Container(
                  height: 295,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF244BA8),
                        Color(0xFF3869DB),
                      ],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(48),
                      bottomRight: Radius.circular(48),
                    ),
                  ),
                ),

                // Scrollable dashboard
                RefreshIndicator(
                  color: blue,
                  onRefresh: _refreshDashboard,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                      top: 35,
                      left: 20,
                      right: 20,
                      bottom: 30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome header
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: Colors.white,
                              child: Text(
                                _studentInitial,
                                style: const TextStyle(
                                  color: blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 28,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'مرحباً بعودتك',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    _studentName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            NotificationBell(userId: _userId),
                            const SizedBox(width: 8),
                            Material(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'المفضلة',
                                onPressed: _openFavorites,
                                icon: const Icon(
                                  Icons.favorite_border_rounded,
                                  color: Colors.white,
                                  size: 27,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 35),

                        const Text(
                          'مستعد لمواصلة تعلم Python؟',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 65),

                        // Learning progress card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: navy.withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    width: 88,
                                    height: 88,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox.expand(
                                          child: CircularProgressIndicator(
                                            value: progress,
                                            strokeWidth: 9,
                                            backgroundColor:
                                                const Color(0xFFE9ECF5),
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                              Color(0xFF3157B7),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '$percentage%',
                                          style: const TextStyle(
                                            color: navy,
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'تقدمك في التعلم',
                                          style: TextStyle(
                                            color: navy,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${data.completedCount} من ${data.lessonCount} درس مكتمل',
                                          style: const TextStyle(
                                            color: Colors.blueGrey,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _openCategories,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: blue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(17),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'ابدأ التعلم الآن',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Icon(Icons.arrow_back_rounded),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Quick access cards
                        Row(
                          children: [
                            Expanded(
                              child: _quickCard(
                                icon: Icons.menu_book_rounded,
                                title: 'الدروس',
                                count: '${data.lessonCount}',
                                color: const Color(0xFF3157B7),
                                background: const Color(0xFFE9EFFF),
                                onTap: _openCategories,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _quickCard(
                                icon: Icons.check_circle_outline_rounded,
                                title: 'المكتملة',
                                count: '${data.completedCount}',
                                color: const Color(0xFF18845A),
                                background: const Color(0xFFE1F5EB),
                                onTap: _openCompletedLessons,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        // Quiz cards
                        Row(
                          children: [
                            Expanded(
                              child: _quickCard(
                                icon: Icons.quiz_outlined,
                                title: 'الاختبارات',
                                color: const Color(0xFF7C4DDB),
                                background: const Color(0xFFF0EAFF),
                                onTap: _openQuizzes,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _quickCard(
                                icon: Icons.bar_chart_rounded,
                                title: 'تقدمي بالاختبارات',
                                color: const Color(0xFFC77700),
                                background: const Color(0xFFFFF1DB),
                                onTap: _openQuizProgress,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Categories heading
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'تصنيفات الدروس',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _openCategories,
                              child: const Text(
                                'عرض الكل',
                                style: TextStyle(
                                  color: blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        if (data.categories.isEmpty)
                          _emptyCategories()
                        else
                          ...data.categories.take(4).map(
                                (category) => _categoryCard(category),
                              ),

                        const SizedBox(height: 22),

                        // Daily motivation
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EEFF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                color: blue,
                                size: 30,
                              ),
                              SizedBox(width: 13),
                              Expanded(
                                child: Text(
                                  'خطوة صغيرة كل يوم تقربك من إتقان Python!',
                                  style: TextStyle(
                                    color: navy,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        // Bottom navigation
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.07),
                blurRadius: 15,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: BottomNavigationBar(
              currentIndex: 0,
              onTap: _onNavigationTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: blue,
              unselectedItemColor: const Color(0xFF68758A),
              selectedFontSize: 12,
              unselectedFontSize: 12,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book_outlined),
                  activeIcon: Icon(Icons.menu_book_rounded),
                  label: 'الدروس',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border_rounded),
                  activeIcon: Icon(Icons.favorite_rounded),
                  label: 'المفضلة',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickCard({
    required IconData icon,
    required String title,
    String count = '',
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xFFF0F1F6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(height: 15),
              if (count.isNotEmpty)
              Text(
                count,
                style: const TextStyle(
                  color: Color(0xFF1D3557),
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                ),
              ),
              if (count.isNotEmpty) const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryCard(LessonCategory category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: ListTile(
        onTap: () => _openLessons(category),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 9,
        ),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFE9EFFF),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.code_rounded,
            color: Color(0xFF3157B7),
            size: 26,
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            color: Color(0xFF1D3557),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          '${category.lessonCount} دروس',
          style: const TextStyle(
            color: Colors.blueGrey,
            fontSize: 13,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 17,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _emptyCategories() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: const Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: Color(0xFFE9EFFF),
            child: Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF3157B7),
              size: 35,
            ),
          ),
          SizedBox(height: 17),
          Text(
            'لا توجد دروس منشورة حالياً',
            style: TextStyle(
              color: Color(0xFF1D3557),
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'ستظهر هنا التصنيفات عند إضافة دروس جديدة',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.blueGrey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardData {
  final List<LessonCategory> categories;
  final int lessonCount;
  final int completedCount;

  const _DashboardData({
    required this.categories,
    required this.lessonCount,
    required this.completedCount,
  });
}
