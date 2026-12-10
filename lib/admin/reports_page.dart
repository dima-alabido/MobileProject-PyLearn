
import 'package:material_ui/material_ui.dart';

import 'reports_repository.dart';

const Color _blue = Color(0xFF3989E8);
const Color _navy = Color(0xFF1D3557);
const Color _background = Color(0xFFF7F9FC);
const Color _teal = Color(0xFF27A88A);

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final ReportsRepository _repository = ReportsRepository();

  String _selectedPeriod = 'آخر 30 يومًا';

  Future<ReportSummary>? _summaryFuture;
  Future<QuizPerformance>? _quizFuture;
  Future<List<ActivityPoint>>? _activityFuture;

  ReportPeriod get _period {
    switch (_selectedPeriod) {
      case 'اليوم':
        return ReportPeriod.today;
      case 'آخر 7 أيام':
        return ReportPeriod.last7Days;
      case 'الكل':
        return ReportPeriod.allTime;
      default:
        return ReportPeriod.last30Days;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _summaryFuture = _repository.getSummary(period: _period);
    _quizFuture = _repository.getQuizPerformance(period: _period);
    _activityFuture = _repository.getActivity(period: _period);
  }

  void _changePeriod(String value) {
    setState(() {
      _selectedPeriod = value;
      _loadReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 650;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                compact ? 8 : 14,
                14,
                8,
              ),
              child: Column(
                children: [
                  _buildHeader(compact),
                  SizedBox(height: compact ? 8 : 12),

                  _buildStatistics(compact),
                  SizedBox(height: compact ? 8 : 12),

                  Expanded(
                    flex: 5,
                    child: _buildActivityCard(),
                  ),

                  SizedBox(height: compact ? 8 : 12),

                  // Both bottom cards have equal width and height.
                  Expanded(
                    flex: 3,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildQuizCard(compact),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildLessonsCard(compact),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader(bool compact) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBFC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: _blue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  'التقارير والإحصائيات',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _navy,
                    fontSize: compact ? 18 : 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: const Color(0xFFDCE6F2),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPeriod,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: _blue,
              ),
              style: const TextStyle(
                color: _navy,
                fontSize: 11,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'اليوم',
                  child: Text('اليوم'),
                ),
                DropdownMenuItem(
                  value: 'آخر 7 أيام',
                  child: Text('آخر 7 أيام'),
                ),
                DropdownMenuItem(
                  value: 'آخر 30 يومًا',
                  child: Text('آخر 30 يومًا'),
                ),
                DropdownMenuItem(
                  value: 'الكل',
                  child: Text('الكل'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _changePeriod(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // Statistics
  Widget _buildStatistics(bool compact) {
    return FutureBuilder<ReportSummary>(
      future: _summaryFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorMessage();
        }

        if (!snapshot.hasData) {
          return _loadingStatistics(compact);
        }

        final data = snapshot.data!;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'إجمالي المستخدمين',
                    value: '${data.totalUsers}',
                    icon: Icons.people_alt_outlined,
                    compact: compact,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    title: 'إجمالي الدروس',
                    value: '${data.totalLessons}',
                    icon: Icons.menu_book_outlined,
                    compact: compact,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 7 : 9),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'إجمالي الاختبارات',
                    value: '${data.totalQuizzes}',
                    icon: Icons.quiz_outlined,
                    compact: compact,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    title: 'المستخدمون النشطون',
                    value: '${data.activeUsers}',
                    icon: Icons.person_outline,
                    compact: compact,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _loadingStatistics(bool compact) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'إجمالي المستخدمين',
                value: '…',
                icon: Icons.people_alt_outlined,
                compact: compact,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                title: 'إجمالي الدروس',
                value: '…',
                icon: Icons.menu_book_outlined,
                compact: compact,
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 7 : 9),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'إجمالي الاختبارات',
                value: '…',
                icon: Icons.quiz_outlined,
                compact: compact,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                title: 'المستخدمون النشطون',
                value: '…',
                icon: Icons.person_outline,
                compact: compact,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _errorMessage() {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Text(
        'تعذر تحميل التقارير من قاعدة البيانات',
        textDirection: TextDirection.rtl,
        style: TextStyle(color: Colors.red),
      ),
    );
  }

  // User activity chart
  Widget _buildActivityCard() {
    return _ReportCard(
      child: Column(
        children: [
          const _SectionTitle(
            title: 'نشاط المستخدمين',
            icon: Icons.insights_rounded,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<ActivityPoint>>(
              future: _activityFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _errorMessage();
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final points = snapshot.data!;

                if (points.isEmpty ||
                    points.every((point) => point.count == 0)) {
                  return const Center(
                    child: Text(
                      'لا يوجد نشاط مسجل خلال هذه الفترة',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(color: _navy),
                    ),
                  );
                }

                return CustomPaint(
                  painter: _ActivityChartPainter(points),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Quiz performance card
  Widget _buildQuizCard(bool compact) {
    return _ReportCard(
      padding: 8,
      child: FutureBuilder<QuizPerformance>(
        future: _quizFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorMessage();
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.max,
            children: [
              const _SectionTitle(
                title: 'أداء الاختبارات',
                icon: Icons.assignment_outlined,
                small: true,
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 38,
                child: Row(
                  children: [
                    Expanded(
                      child: _ScoreBox(
                        value: data.attempts == 0
                            ? '—'
                            : '${data.lowestScore.round()}%',
                        label: 'أقل درجة',
                        color: const Color(0xFFD45B55),
                        background: const Color(0xFFFDEEEF),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _ScoreBox(
                        value: data.attempts == 0
                            ? '—'
                            : '${data.highestScore.round()}%',
                        label: 'أعلى درجة',
                        color: _teal,
                        background: const Color(0xFFE5F7F0),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _ScoreBox(
                        value: data.attempts == 0
                            ? '—'
                            : '${data.averageScore.round()}%',
                        label: 'المتوسط',
                        color: _blue,
                        background: const Color(0xFFE8F2FD),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'عدد المحاولات: ${data.attempts}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Lesson statistics card
  Widget _buildLessonsCard(bool compact) {
    return _ReportCard(
      padding: 8,
      child: FutureBuilder<ReportSummary>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorMessage();
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle(
                title: 'إحصائيات الدروس',
                icon: Icons.menu_book_outlined,
                small: compact,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: _LessonStat(
                    title: 'الدروس المكتملة',
                    value: '${snapshot.data!.completedLessons}',
                    icon: Icons.check_circle_outline,
                    color: _teal,
                    compact: compact,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Statistics card
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool compact;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 65 : 76,
      padding: EdgeInsets.all(compact ? 8 : 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDCE6F2),
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 7 : 9),
            decoration: const BoxDecoration(
              color: Color(0xFFE5F1FE),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: _blue,
              size: compact ? 21 : 25,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: _navy,
                    fontSize: compact ? 9 : 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: _blue,
                    fontSize: compact ? 20 : 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// White report card
class _ReportCard extends StatelessWidget {
  final Widget child;
  final double padding;

  const _ReportCard({
    required this.child,
    this.padding = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDCE6F2),
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Section title
class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool small;

  const _SectionTitle({
    required this.title,
    required this.icon,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F1FE),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            color: _blue,
            size: small ? 17 : 20,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: _navy,
              fontSize: small ? 11 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// Score box
class _ScoreBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color background;

  const _ScoreBox({
    required this.value,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  height: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 7,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Lesson statistic
class _LessonStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool compact;

  const _LessonStat({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 8,
        vertical: compact ? 6 : 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: compact ? 17 : 20,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: _navy,
                fontSize: compact ? 9 : 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: compact ? 14 : 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Activity chart based on activity records returned by SQLite.
class _ActivityChartPainter extends CustomPainter {
  final List<ActivityPoint> points;

  _ActivityChartPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }

    const leftPadding = 28.0;
    const rightPadding = 8.0;
    const topPadding = 8.0;
    const bottomPadding = 25.0;

    final chartWidth = size.width - leftPadding - rightPadding;
    final chartHeight = size.height - topPadding - bottomPadding;

    final maxCount = points.fold<int>(
      0,
      (max, point) => point.count > max ? point.count : max,
    );

    final scaleMax = maxCount == 0 ? 1 : maxCount;

    final gridPaint = Paint()
      ..color = const Color(0xFFE7EDF5)
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = _blue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Horizontal grid lines and labels
    for (int i = 0; i < 6; i++) {
      final y = topPadding + chartHeight * i / 5;

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      final label = TextPainter(
        text: TextSpan(
          text: (scaleMax * (5 - i) / 5).round().toString(),
          style: const TextStyle(
            color: _navy,
            fontSize: 9,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      label.paint(
        canvas,
        Offset(0, y - label.height / 2),
      );
    }

    // Chart points
    final chartPoints = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPadding + chartWidth / 2
          : leftPadding +
              chartWidth * i / (points.length - 1);

      final y = topPadding +
          chartHeight * (1 - points[i].count / scaleMax);

      chartPoints.add(Offset(x, y));

      if (points.length <= 7 ||
          i == 0 ||
          i == points.length - 1 ||
          i == points.length ~/ 2) {
        final date = points[i].date;

        final label = TextPainter(
          text: TextSpan(
            text: '${date.day}/${date.month}',
            style: const TextStyle(
              color: _navy,
              fontSize: 8,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        label.paint(
          canvas,
          Offset(x - label.width / 2, size.height - 18),
        );
      }
    }

    // Draw line
    final path = Path()
      ..moveTo(
        chartPoints.first.dx,
        chartPoints.first.dy,
      );

    for (int i = 1; i < chartPoints.length; i++) {
      path.lineTo(
        chartPoints[i].dx,
        chartPoints[i].dy,
      );
    }

    // Filled area under the line
    final fillPath = Path.from(path)
      ..lineTo(
        chartPoints.last.dx,
        topPadding + chartHeight,
      )
      ..lineTo(
        chartPoints.first.dx,
        topPadding + chartHeight,
      )
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x553989E8),
          Color(0x083989E8),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(
          leftPadding,
          topPadding,
          chartWidth,
          chartHeight,
        ),
      );

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // Draw points
    final pointPaint = Paint()..color = _blue;
    final centerPaint = Paint()..color = Colors.white;

    for (final point in chartPoints) {
      canvas.drawCircle(point, 4, pointPaint);
      canvas.drawCircle(point, 2, centerPaint);
    }
  }

  @override
  bool shouldRepaint(
    covariant _ActivityChartPainter oldDelegate,
  ) {
    return oldDelegate.points != points;
  }
}
