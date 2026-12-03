import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/markdown_content.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'certificate_dialog.dart';

class CoursePlayerScreen extends StatefulWidget {
  const CoursePlayerScreen({
    super.key,
    required this.apiClient,
    required this.enrollmentId,
    this.initialTitle,
  });

  final FactoryApiClient apiClient;
  final String enrollmentId;
  final String? initialTitle;

  @override
  State<CoursePlayerScreen> createState() => _CoursePlayerScreenState();
}

class _CoursePlayerScreenState extends State<CoursePlayerScreen> {
  EnrollmentDetail? _detail;
  String? _selectedLessonId;
  bool _isLoading = true;
  bool _isUpdatingProgress = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEnrollment();
  }

  Future<void> _loadEnrollment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail =
          await widget.apiClient.getEnrollmentDetail(widget.enrollmentId);
      if (!mounted) {
        return;
      }
      final allLessons = detail.modules.expand((m) => m.lessons).toList();
      EnrollmentLessonItem? initial;
      for (final lesson in allLessons) {
        if (!lesson.completed) {
          initial = lesson;
          break;
        }
      }
      initial ??= allLessons.isNotEmpty ? allLessons.first : null;

      setState(() {
        _detail = detail;
        _selectedLessonId ??= initial?.id;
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
        _error = 'No se pudo cargar el contenido del curso.';
        _isLoading = false;
      });
    }
  }

  EnrollmentLessonItem? get _selectedLesson {
    final detail = _detail;
    if (detail == null) {
      return null;
    }
    for (final module in detail.modules) {
      for (final lesson in module.lessons) {
        if (lesson.id == _selectedLessonId) {
          return lesson;
        }
      }
    }
    final all = detail.modules.expand((m) => m.lessons);
    return all.isNotEmpty ? all.first : null;
  }

  Future<void> _toggleLessonCompleted(EnrollmentLessonItem lesson) async {
    final detail = _detail;
    if (detail == null ||
        _isUpdatingProgress ||
        detail.status == EnrollmentStatus.revoked) {
      return;
    }

    setState(() => _isUpdatingProgress = true);
    try {
      final response = await widget.apiClient.updateLessonProgress(
        enrollmentId: detail.id,
        lessonId: lesson.id,
        completed: !lesson.completed,
      );
      if (!mounted) {
        return;
      }
      final wasAvailable = detail.certificateAvailable;
      final updated = detail.applyProgressUpdate(response);
      setState(() {
        _detail = updated;
        _isUpdatingProgress = false;
      });
      if (!wasAvailable && updated.certificateAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '¡Enhorabuena! Has completado el 100 % y ya puedes descargar tu certificado.',
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isUpdatingProgress = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isUpdatingProgress = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo actualizar el progreso de la lección.'),
        ),
      );
    }
  }

  void _openCertificate() {
    final detail = _detail;
    if (detail == null || !detail.certificateAvailable) {
      return;
    }
    CertificateDialog.show(
      context: context,
      apiClient: widget.apiClient,
      enrollmentId: detail.id,
      courseTitle: detail.courseTitle,
      studentName: detail.studentName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.courseTitle ?? widget.initialTitle ?? 'Curso'),
      ),
      body: _isLoading
          ? const LoadingView(message: 'Cargando lecciones y progreso…')
          : _error != null
              ? ErrorRetryView(message: _error!, onRetry: _loadEnrollment)
              : detail == null
                  ? const SizedBox.shrink()
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 880;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: ConstrainedBox(
                              constraints:
                                  const BoxConstraints(maxWidth: 1180),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _buildProgressBanner(context, detail),
                                  const SizedBox(height: 16),
                                  if (detail.status == EnrollmentStatus.revoked)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.dangerBg,
                                          borderRadius: BorderRadius.circular(
                                            FactoryCampusTheme.controlRadius,
                                          ),
                                          border: Border.all(
                                            color: AppColors.dangerBorder,
                                          ),
                                        ),
                                        child: const Text(
                                          'Esta matrícula ha sido revocada tras un reembolso. El progreso queda bloqueado en solo lectura.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.dangerText,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (isWide)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        SizedBox(
                                          width: 340,
                                          child: _buildModuleAccordion(
                                            context,
                                            detail,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildLessonReader(
                                            context,
                                            detail,
                                          ),
                                        ),
                                      ],
                                    )
                                  else ...<Widget>[
                                    _buildLessonReader(context, detail),
                                    const SizedBox(height: 16),
                                    _buildModuleAccordion(context, detail),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }

  Widget _buildProgressBanner(BuildContext context, EnrollmentDetail detail) {
    final textTheme = Theme.of(context).textTheme;
    final accent = parseHexColor(detail.courseAccent);

    return Card(
      clipBehavior: Clip.antiAlias,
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
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(detail.courseTitle, style: textTheme.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            '${detail.editionName} · ${detail.studentName}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusBadge.fromTuple(
                      SpanishLabels.enrollmentStatus(detail.status),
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
                          key: const Key('course_progress_bar'),
                          value: detail.progressPercent / 100.0,
                          minHeight: 8,
                          backgroundColor: AppColors.surfaceSubtle,
                          color: AppColors.accentTeal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${detail.progressPercent} %',
                      key: const Key('course_progress_percent'),
                      style: FactoryCampusTheme.tabularNumberStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentTeal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      '${detail.completedLessons} de ${detail.totalLessons} lecciones completadas',
                      style: textTheme.bodySmall,
                    ),
                    if (detail.certificateAvailable)
                      FilledButton.icon(
                        key: const Key('view_certificate_button'),
                        onPressed: _openCertificate,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accentTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        icon: const Icon(
                          Icons.workspace_premium_rounded,
                          size: 18,
                        ),
                        label: const Text('Ver certificado'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleAccordion(BuildContext context, EnrollmentDetail detail) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final module in detail.modules)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                initiallyExpanded: true,
                title: Text(
                  'Módulo ${module.orderIndex} · ${module.title}',
                  style: textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                subtitle: Text(
                  '${module.completedCount} / ${module.lessons.length} completadas',
                  style: textTheme.bodySmall,
                ),
                children: <Widget>[
                  const Divider(),
                  for (final lesson in module.lessons)
                    ListTile(
                      key: Key('player_lesson_${lesson.id}'),
                      selected: lesson.id == _selectedLesson?.id,
                      selectedTileColor: AppColors.primary50,
                      leading: Icon(
                        lesson.completed
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: lesson.completed
                            ? AppColors.accentTeal
                            : AppColors.textMuted,
                        size: 20,
                      ),
                      title: Text(
                        lesson.title,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: lesson.id == _selectedLesson?.id
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      subtitle: Text(
                        '${lesson.durationMinutes} min',
                        style: textTheme.bodySmall,
                      ),
                      onTap: () =>
                          setState(() => _selectedLessonId = lesson.id),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLessonReader(BuildContext context, EnrollmentDetail detail) {
    final lesson = _selectedLesson;
    if (lesson == null) {
      return const EmptyStateView(
        icon: Icons.article_outlined,
        title: 'Sin lecciones disponibles',
        subtitle: 'Este curso todavía no tiene lecciones publicadas.',
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final canEdit = detail.status != EnrollmentStatus.revoked;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        lesson.title,
                        key: const Key('active_lesson_title'),
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Duración estimada: ${lesson.durationMinutes} min',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                StatusBadge(
                  label: lesson.completed ? 'Completada' : 'Pendiente',
                  tone: lesson.completed
                      ? StatusTone.success
                      : StatusTone.neutral,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            MarkdownContent(markdown: lesson.contentMarkdown),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Checkbox(
                      key: const Key('lesson_completed_checkbox'),
                      value: lesson.completed,
                      onChanged: canEdit && !_isUpdatingProgress
                          ? (_) => _toggleLessonCompleted(lesson)
                          : null,
                    ),
                    GestureDetector(
                      onTap: canEdit && !_isUpdatingProgress
                          ? () => _toggleLessonCompleted(lesson)
                          : null,
                      child: Text(
                        lesson.completed
                            ? 'Lección completada'
                            : 'Marcar como completada',
                        style: textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  key: const Key('toggle_lesson_completed_button'),
                  onPressed: canEdit && !_isUpdatingProgress
                      ? () => _toggleLessonCompleted(lesson)
                      : null,
                  style: lesson.completed
                      ? FilledButton.styleFrom(
                          backgroundColor: AppColors.surfaceSubtle,
                          foregroundColor: AppColors.textPrimary,
                        )
                      : null,
                  icon: _isUpdatingProgress
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          lesson.completed
                              ? Icons.undo_rounded
                              : Icons.check_rounded,
                          size: 18,
                        ),
                  label: Text(
                    lesson.completed
                        ? 'Marcar como pendiente'
                        : 'Completar lección',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
