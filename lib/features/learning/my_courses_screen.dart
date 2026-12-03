import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'course_player_screen.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({
    super.key,
    required this.apiClient,
    this.onExploreCatalog,
  });

  final FactoryApiClient apiClient;
  final VoidCallback? onExploreCatalog;

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  EnrollmentStatus? _statusFilter;
  List<Enrollment> _enrollments = const <Enrollment>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEnrollments();
  }

  Future<void> _loadEnrollments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await widget.apiClient.listEnrollments(
        status: _statusFilter,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _enrollments = response.items;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'No se pudieron cargar tus matrículas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openCoursePlayer(Enrollment enrollment) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CoursePlayerScreen(
          apiClient: widget.apiClient,
          enrollmentId: enrollment.id,
          initialTitle: enrollment.courseTitle,
        ),
      ),
    );
    if (mounted) {
      await _loadEnrollments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _loadEnrollments,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Mi campus', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Continúa tus cursos, marca lecciones completadas y obtén tu certificado al llegar al 100 %.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          ChoiceChip(
                            label: const Text('Todas'),
                            selected: _statusFilter == null,
                            onSelected: (_) {
                              setState(() => _statusFilter = null);
                              _loadEnrollments();
                            },
                          ),
                          for (final status in EnrollmentStatus.values)
                            ChoiceChip(
                              label: Text(
                                SpanishLabels.enrollmentStatus(status).$1,
                              ),
                              selected: _statusFilter == status,
                              onSelected: (selected) {
                                setState(() {
                                  _statusFilter = selected ? status : null;
                                });
                                _loadEnrollments();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: LoadingView(message: 'Cargando tus cursos…'),
            )
          else if (_error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorRetryView(
                message: _error!,
                onRetry: _loadEnrollments,
              ),
            )
          else if (_enrollments.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.school_outlined,
                title: 'Todavía no tienes matrículas aquí',
                subtitle:
                    'Explora el catálogo para matricularte en una edición activa o próxima.',
                action: widget.onExploreCatalog != null
                    ? FilledButton(
                        onPressed: widget.onExploreCatalog,
                        child: const Text('Explorar catálogo'),
                      )
                    : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < _enrollments.length; i++) ...<Widget>[
                          _EnrollmentCard(
                            enrollment: _enrollments[i],
                            onTap: () => _openCoursePlayer(_enrollments[i]),
                          ),
                          if (i < _enrollments.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EnrollmentCard extends StatelessWidget {
  const _EnrollmentCard({
    required this.enrollment,
    required this.onTap,
  });

  final Enrollment enrollment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = parseHexColor(enrollment.courseAccent);

    return Card(
      key: Key('enrollment_card_${enrollment.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(height: 5, color: accent),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              enrollment.courseTitle,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${enrollment.editionName} · Matriculada el ${SpanishLabels.formatDateEs(enrollment.enrolledAt)}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.fromTuple(
                        SpanishLabels.enrollmentStatus(enrollment.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            FactoryCampusTheme.pillRadius,
                          ),
                          child: LinearProgressIndicator(
                            value: enrollment.progressPercent / 100.0,
                            minHeight: 7,
                            backgroundColor: AppColors.surfaceSubtle,
                            color: enrollment.status == EnrollmentStatus.revoked
                                ? AppColors.dangerText
                                : AppColors.accentTeal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${enrollment.progressPercent} %',
                        style: FactoryCampusTheme.tabularNumberStyle.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Text(
                        '${enrollment.completedLessons} / ${enrollment.totalLessons} lecciones',
                        style: textTheme.bodySmall,
                      ),
                      if (enrollment.certificateAvailable) ...<Widget>[
                        const SizedBox(width: 10),
                        const StatusBadge(
                          label: 'Certificado listo',
                          tone: StatusTone.success,
                          icon: Icons.workspace_premium_rounded,
                        ),
                      ],
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
