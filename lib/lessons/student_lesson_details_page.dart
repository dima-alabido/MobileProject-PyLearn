
import 'package:material_ui/material_ui.dart';

import '../admin_content/content_repository.dart';
import '../admin_content/models.dart';

class StudentLessonDetailsPage extends StatefulWidget {
  final Lesson lesson;
  final Map<String, Object?> user;

  const StudentLessonDetailsPage({
    super.key,
    required this.lesson,
    required this.user,
  });

  @override
  State<StudentLessonDetailsPage> createState() =>
      _StudentLessonDetailsPageState();
}

class _StudentLessonDetailsPageState
    extends State<StudentLessonDetailsPage> {
  final ContentRepository _repo = ContentRepository();

  bool _isFavorite = false;
  bool _isCompleted = false;
  bool _loading = true;
  bool _saving = false;

  int get _userId {
    final value = widget.user['id'];
    return value is int ? value : int.parse(value.toString());
  }

  int get _lessonId => widget.lesson.id!;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final results = await Future.wait([
        _repo.isFavorite(_userId, _lessonId),
        _repo.isLessonCompleted(_userId, _lessonId),
      ]);

      if (!mounted) return;

      setState(() {
        _isFavorite = results[0];
        _isCompleted = results[1];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleFavorite() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      await _repo.toggleFavorite(_userId, _lessonId);

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _saving = false;
      });

      _showMessage(
        _isFavorite
            ? 'تمت إضافة الدرس إلى المفضلة'
            : 'تمت إزالة الدرس من المفضلة',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('تعذر تحديث المفضلة');
    }
  }

  Future<void> _toggleCompleted() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      if (_isCompleted) {
        await _repo.unmarkLessonCompleted(_userId, _lessonId);
      } else {
        await _repo.markLessonCompleted(_userId, _lessonId);
      }

      if (!mounted) return;

      setState(() {
        _isCompleted = !_isCompleted;
        _saving = false;
      });

      _showMessage(
        _isCompleted
            ? 'أحسنت! تم إكمال الدرس'
            : 'تم إلغاء إكمال الدرس',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('تعذر تحديث تقدمك');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);
    const background = Color(0xFFF4F5FC);

    final lesson = widget.lesson;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Container(
                color: background,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: navy,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'تفاصيل الدرس',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'المفضلة',
                      onPressed: _loading || _saving
                          ? null
                          : _toggleFavorite,
                      icon: Icon(
                        _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isFavorite ? Colors.red : blue,
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable lesson content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Lesson header
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 25),
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF244BA8),
                              Color(0xFF3869DB),
                            ],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.circular(27),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.17),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                lesson.categoryName.isEmpty
                                    ? 'درس Python'
                                    : lesson.categoryName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 19),
                            Text(
                              lesson.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                Icon(
                                  Icons.code_rounded,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'تعلم البرمجة خطوة بخطوة',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Lesson explanation
                      _sectionTitle(
                        'شرح الدرس',
                        Icons.menu_book_rounded,
                      ),
                      const SizedBox(height: 12),
                      _whiteCard(
                        child: Text(
                          lesson.content,
                          style: const TextStyle(
                            color: navy,
                            fontSize: 16,
                            height: 1.9,
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      // Python code examples
                      _sectionTitle(
                        'مثال Python',
                        Icons.code_rounded,
                      ),
                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 21),
                        child: Text(
                          'شاهد المثال البرمجي وتعرف على طريقة عمله.',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),

                      if (lesson.codeExample.trim().isNotEmpty)
                        _codeCard(lesson.codeExample)
                      else
                        _emptyCodeCard(),

                      // Expected output
                      const SizedBox(height: 25),
                      _sectionTitle(
                        'الناتج المتوقع',
                        Icons.terminal_rounded,
                      ),
                      const SizedBox(height: 12),

                      if (lesson.codeOutput.trim().isNotEmpty)
                        _outputCard(lesson.codeOutput)
                      else
                        _emptyOutputCard(),

                      // Completion status
                      const SizedBox(height: 27),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _completionCard(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    const navy = Color(0xFF1D3557);
    const blue = Color(0xFF3157B7);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFE9EFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: blue, size: 22),
          ),
          const SizedBox(width: 11),
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: child,
    );
  }

  Widget _codeCard(String code) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF18283F),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D3557).withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Code panel heading
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 13,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF223954),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.code_rounded,
                  color: Color(0xFF8DBBFF),
                  size: 19,
                ),
                SizedBox(width: 9),
                Text(
                  'Python',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Spacer(),
                Text(
                  '.py',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Code content
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                code,
                style: const TextStyle(
                  color: Color(0xFFE6F0FF),
                  fontSize: 15,
                  height: 1.8,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCodeCard() {
    return _emptyExampleCard(
      icon: Icons.code_rounded,
      message: 'لم تتم إضافة مثال برمجي لهذا الدرس بعد',
    );
  }

  Widget _outputCard(String output) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5ED),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFD2E9DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF278052),
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Output',
                style: TextStyle(
                  color: Color(0xFF276749),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              output,
              style: const TextStyle(
                color: Color(0xFF276749),
                fontSize: 15,
                height: 1.8,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyOutputCard() {
    return _emptyExampleCard(
      icon: Icons.terminal_rounded,
      message: 'لم تتم إضافة ناتج متوقع لهذا المثال بعد',
    );
  }

  Widget _emptyExampleCard({
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 30),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _completionCard() {
    const blue = Color(0xFF3157B7);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _isCompleted
            ? const Color(0xFFE6F5EC)
            : Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: _isCompleted
              ? const Color(0xFFCDE8D7)
              : const Color(0xFFE9ECF3),
        ),
      ),
      child: Column(
        children: [
          if (_isCompleted) ...[
            const Icon(
              Icons.celebration_rounded,
              color: Color(0xFF278052),
              size: 34,
            ),
            const SizedBox(height: 8),
            const Text(
              'أحسنت! لقد أكملت هذا الدرس',
              style: TextStyle(
                color: Color(0xFF276749),
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 15),
          ] else ...[
            const Text(
              'هل انتهيت من هذا الدرس؟',
              style: TextStyle(
                color: Color(0xFF1D3557),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'حدد الدرس كمكتمل لتحديث تقدمك في التعلم.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 15),
          ],
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading || _saving
                  ? null
                  : _toggleCompleted,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _isCompleted
                          ? Icons.undo_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
              label: Text(
                _saving
                    ? 'جارٍ الحفظ...'
                    : _isCompleted
                        ? 'إلغاء إكمال الدرس'
                        : 'تحديد الدرس كمكتمل',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isCompleted
                    ? const Color(0xFF278052)
                    : blue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
