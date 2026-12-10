import 'package:material_ui/material_ui.dart';

import 'package:material_ui/material_ui.dart';

import 'users_page.dart';
import 'reports_page.dart';
import '../auth/welcome_page.dart';
import '../admin_content/common.dart';
import '../admin_content/content_repository.dart';
import '../admin_content/lessons_pages.dart';
import '../admin_content/quizzes_pages.dart';
import '../database/database_helper.dart';

class AdminDashboard extends StatefulWidget {
  final String adminName;

  const AdminDashboard({
    super.key,
    required this.adminName,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  late Future<({int users, int lessons, int quizzes})>
      _dashboardCountsFuture;

  final List<String> pageTitles = [
    'الرئيسية',
    'الدروس',
    'الاختبارات',
    'التقارير',
    'المستخدمون',
  ];

  final List<IconData> pageIcons = [
    Icons.home_rounded,
    Icons.menu_book_rounded,
    Icons.quiz_rounded,
    Icons.bar_chart_rounded,
    Icons.people_alt_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _dashboardCountsFuture = _loadDashboardCounts();
  }

  // Load dashboard statistics from the database.
  Future<({int users, int lessons, int quizzes})>
      _loadDashboardCounts() async {
    final studentCount =
        await DatabaseHelper.instance.getStudentCount();

    final contentCounts = await ContentRepository().getCounts();

    return (
      users: studentCount,
      lessons: (contentCounts.lessons as num).toInt(),
      quizzes: (contentCounts.quizzes as num).toInt(),
    );
  }

  // Refresh dashboard statistics.
  Future<void> _refreshDashboardCounts() async {
    if (!mounted) return;

    setState(() {
      _dashboardCountsFuture = _loadDashboardCounts();
    });

    try {
      await _dashboardCountsFuture;
    } catch (_) {
      // FutureBuilder displays the error state.
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text(
          'هل تريد تسجيل الخروج والعودة إلى الصفحة الرئيسية؟',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3989E8),
              foregroundColor: Colors.white,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (!mounted || shouldLogout != true) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => WelcomePage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3989E8),
                      Color(0xFF1762B8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(
                  child: Text(
                    '</>',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PyLearn',
                    style: TextStyle(
                      color: Color(0xFF1D3557),
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'تعلم لغة البايثون',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: _logout,
              icon: const Icon(
                Icons.logout_rounded,
                color: Color(0xFF1D3557),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: IndexedStack(
            index: selectedIndex,
            children: [
              _buildHomePage(),
              selectedIndex == 1
                  ? PyScope(
                      child: ManageLessonsPage(embedded: true),
                    )
                  : const SizedBox.shrink(),
              selectedIndex == 2
                  ? PyScope(
                      child: ManageQuizzesPage(embedded: true),
                    )
                  : const SizedBox.shrink(),
              const ReportsPage(),
              const UsersPage(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });

            if (index == 0) {
              _refreshDashboardCounts();
            }
          },
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFDCEBFC),
          labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,
          destinations: List.generate(
            pageTitles.length,
            (index) => NavigationDestination(
              icon: Icon(pageIcons[index]),
              label: pageTitles[index],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomePage() {
    final name = widget.adminName.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مرحباً${name.isEmpty ? '' : '، $name'} 👋',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1D3557),
            ),
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'لوحة التحكم',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D3557),
                ),
              ),
              IconButton(
                tooltip: 'تحديث الإحصائيات',
                onPressed: _refreshDashboardCounts,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Color(0xFF3989E8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStats(),
          const SizedBox(height: 30),
          const Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                color: Color(0xFF1D3557),
                size: 26,
              ),
              SizedBox(width: 8),
              Text(
                'إجراءات سريعة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D3557),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildQuickAction(
            title: 'إدارة المستخدمين',
            icon: Icons.people_alt_rounded,
            color: const Color(0xFF3989E8),
            onTap: () => _openPage(4),
          ),
          const SizedBox(height: 12),
          _buildQuickAction(
            title: 'إدارة الدروس',
            icon: Icons.menu_book_rounded,
            color: const Color(0xFF27A88A),
            onTap: () => _openPage(1),
          ),
          const SizedBox(height: 12),
          _buildQuickAction(
            title: 'إدارة الاختبارات',
            icon: Icons.quiz_rounded,
            color: const Color(0xFF9270DB),
            onTap: () => _openPage(2),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Display statistics from SQLite.
  Widget _buildStats() {
    return FutureBuilder<
        ({int users, int lessons, int quizzes})>(
      future: _dashboardCountsFuture,
      builder: (context, snapshot) {
        final counts = snapshot.data;

        return Column(
          children: [
            _buildStatCard(
              title: 'إجمالي المستخدمين',
              value: snapshot.hasError
                  ? '—'
                  : (counts?.users.toString() ?? '…'),
              icon: Icons.people_alt_rounded,
              color: const Color(0xFF3989E8),
            ),
            const SizedBox(height: 14),
            _buildStatCard(
              title: 'إجمالي الدروس',
              value: snapshot.hasError
                  ? '—'
                  : (counts?.lessons.toString() ?? '…'),
              icon: Icons.menu_book_rounded,
              color: const Color(0xFF27A88A),
            ),
            const SizedBox(height: 14),
            _buildStatCard(
              title: 'إجمالي الاختبارات',
              value: snapshot.hasError
                  ? '—'
                  : (counts?.quizzes.toString() ?? '…'),
              icon: Icons.quiz_rounded,
              color: const Color(0xFF9270DB),
            ),
          ],
        );
      },
    );
  }

  void _openPage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF667085),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1D3557),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1D3557),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


