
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: colors.onSurface),
          title: Text(
            'الدروس المفضلة',
            style: TextStyle(
              color: colors.onSurface,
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
                return Center(
                  child: CircularProgressIndicator(
                    color: colors.primary,
                  ),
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
                      Text(
                        'تعذر تحميل الدروس المفضلة',
                        style: TextStyle(color: colors.onSurface),
                      ),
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
                  color: colors.primary,
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 130),
                      Icon(
                        Icons.favorite_border_rounded,
                        color: colors.primary,
                        size: 55,
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'لا توجد دروس في المفضلة بعد',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'أضف الدروس التي تريد الرجوع إليها لاحقاً',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: colors.primary,
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'دروسك المحفوظة',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${lessons.length} درس محفوظ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...lessons.map(
                      (lesson) => _favoriteCard(context, lesson),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _favoriteCard(BuildContext context, Lesson lesson) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant,
        ),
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
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.favorite_rounded,
            color: colors.primary,
          ),
        ),
        title: Text(
          lesson.title,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          lesson.categoryName,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: colors.primary,
          size: 17,
        ),
        onTap: () => widget.onLessonTap(lesson),
      ),
    );
  }
}