

import 'package:material_ui/material_ui.dart';

import '../admin_content/content_repository.dart';
import '../admin_content/models.dart';

class StudentFavoritesPage extends StatefulWidget {
  final Map<String, Object?> user;
  final ValueChanged<Lesson> onLessonTap;

  const StudentFavoritesPage({
    super.key,
    required this.user,
    required this.onLessonTap,
  });

  @override
  State<StudentFavoritesPage> createState() =>
      _StudentFavoritesPageState();
}

class _StudentFavoritesPageState extends State<StudentFavoritesPage> {
  final ContentRepository _repo = ContentRepository();

  late Future<List<Lesson>> _favoritesFuture;

  int get _userId {
    final id = widget.user['id'];
    return id is int ? id : int.parse(id.toString());
  }

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    _favoritesFuture = _repo.getFavoriteLessons(_userId);
  }

  Future<void> _refresh() async {
    setState(_loadFavorites);
    await _favoritesFuture;
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3989E8);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F9FC),
          elevation: 0,
          iconTheme: const IconThemeData(color: navy),
          title: const Text(
            'الدروس المفضلة',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: SafeArea(
          child: FutureBuilder<List<Lesson>>(
            future: _favoritesFuture,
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
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text('تعذر تحميل الدروس المفضلة'),
                      TextButton(
                        onPressed: _refresh,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }

              final lessons = snapshot.data ?? [];

              if (lessons.isEmpty) {
                return RefreshIndicator(
                  color: blue,
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 130),
                      Icon(
                        Icons.favorite_border_rounded,
                        color: blue,
                        size: 55,
                      ),
                      SizedBox(height: 16),
                      Center(
                        child: Text(
                          'لا توجد دروس في المفضلة بعد',
                          style: TextStyle(
                            color: navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(
                        child: Text(
                          'أضف الدروس التي تريد الرجوع إليها لاحقاً',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: blue,
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'دروسك المحفوظة',
                      style: TextStyle(
                        color: navy,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${lessons.length} درس محفوظ',
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...lessons.map(_favoriteCard),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _favoriteCard(Lesson lesson) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3989E8);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.favorite_rounded,
            color: Color(0xFFE87991),
          ),
        ),
        title: Text(
          lesson.title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          lesson.categoryName,
          style: const TextStyle(
            color: Colors.blueGrey,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: blue,
          size: 17,
        ),
        onTap: () => widget.onLessonTap(lesson),
      ),
    );
  }
}
