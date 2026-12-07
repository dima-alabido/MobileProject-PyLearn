
import 'package:material_ui/material_ui.dart';

import '../admin_content/content_repository.dart';
import '../admin_content/models.dart';

class StudentCategoriesPage extends StatefulWidget {
  final ValueChanged<LessonCategory> onCategoryTap;

  const StudentCategoriesPage({
    super.key,
    required this.onCategoryTap,
  });

  @override
  State<StudentCategoriesPage> createState() =>
      _StudentCategoriesPageState();
}

class _StudentCategoriesPageState
    extends State<StudentCategoriesPage> {
  final ContentRepository _repo = ContentRepository();

  late Future<List<LessonCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _repo.getStudentCategories();
  }

  Future<void> _refresh() async {
    setState(() {
      _categoriesFuture = _repo.getStudentCategories();
    });
    await _categoriesFuture;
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
        body: SafeArea(
          child: FutureBuilder<List<LessonCategory>>(
            future: _categoriesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: blue),
                );
              }

              if (snapshot.hasError) {
                return _errorState();
              }

              final categories = snapshot.data ?? [];

              return RefreshIndicator(
                color: blue,
                onRefresh: _refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                          20, 12, 20, 32,
                        ),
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
                            bottomLeft: Radius.circular(38),
                            bottomRight: Radius.circular(38),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                const Text(
                                  'PyLearn',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 19,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'تصنيفات الدروس',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 27,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'اختر المجال الذي تريد تعلمه وابدأ رحلتك في Python.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.category_outlined,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${categories.length} تصنيفات متاحة',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Section heading
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20, 27, 20, 15,
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'استكشف التصنيفات',
                                style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            Text(
                              '${categories.length} تصنيفات',
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Empty state or categories
                    if (categories.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _emptyState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          20, 0, 20, 30,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _categoryCard(
                                categories[index],
                                index,
                              );
                            },
                            childCount: categories.length,
                          ),
                        ),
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

  Widget _categoryCard(LessonCategory category, int index) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);

    final iconData = [
      Icons.code_rounded,
      Icons.data_object_rounded,
      Icons.functions_rounded,
      Icons.terminal_rounded,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE9ECF3),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => widget.onCategoryTap(category),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 57,
                  height: 57,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EFFF),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    iconData[index % iconData.length],
                    color: blue,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${category.lessonCount} دروس متاحة',
                        style: const TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F4FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: blue,
                    size: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EFFF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: blue,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'لا توجد تصنيفات منشورة حالياً',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'ستظهر التصنيفات هنا عند إضافة الدروس ونشرها.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 18),
            TextButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('تحديث الصفحة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 45,
          ),
          const SizedBox(height: 12),
          const Text('تعذر تحميل التصنيفات'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _refresh,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
