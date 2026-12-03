import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/markdown_content.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'checkout_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.apiClient,
    required this.courseId,
    this.initialTitle,
    this.onCheckoutSuccess,
  });

  final FactoryApiClient apiClient;
  final String courseId;
  final String? initialTitle;
  final ValueChanged<CheckoutResponse>? onCheckoutSuccess;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  CourseDetail? _course;
  Edition? _selectedEdition;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await widget.apiClient.getCourseDetail(widget.courseId);
      if (!mounted) {
        return;
      }
      Edition? defaultEdition;
      for (final edition in detail.editions) {
        if (edition.isAvailableForCheckout) {
          defaultEdition = edition;
          break;
        }
      }
      defaultEdition ??= detail.editions.isNotEmpty ? detail.editions.first : null;

      setState(() {
        _course = detail;
        _selectedEdition = defaultEdition;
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
        _error = 'No se pudo cargar el detalle del curso.';
        _isLoading = false;
      });
    }
  }

  void _openPreviewLesson(Lesson lesson) {
    final content = lesson.contentMarkdown;
    if (content == null || content.trim().isEmpty) {
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          maxChildSize: 0.94,
          minChildSize: 0.45,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: <Widget>[
                      const StatusBadge(
                        label: 'Vista previa',
                        tone: StatusTone.info,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          lesson.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    child: MarkdownContent(markdown: content),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openCheckout() async {
    final course = _course;
    final edition = _selectedEdition;
    if (course == null || edition == null) {
      return;
    }

    final result = await CheckoutSheet.show(
      context: context,
      apiClient: widget.apiClient,
      course: course,
      edition: edition,
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Matrícula confirmada (${result.order.orderNumber}). Ya tienes acceso al curso.',
          ),
        ),
      );
      widget.onCheckoutSuccess?.call(result);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = _course;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(course?.title ?? widget.initialTitle ?? 'Detalle del curso'),
      ),
      body: _isLoading
          ? const LoadingView(message: 'Cargando temario y ediciones…')
          : _error != null
              ? ErrorRetryView(message: _error!, onRetry: _loadDetail)
              : course == null
                  ? const SizedBox.shrink()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 920),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _buildHeroCard(context, course),
                              const SizedBox(height: 20),
                              Text(
                                'Ediciones disponibles',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              if (course.editions.isEmpty)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Todavía no hay ediciones abiertas para este curso.',
                                      style: textTheme.bodySmall,
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: <Widget>[
                                    for (final edition in course.editions)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: _EditionOptionCard(
                                          edition: edition,
                                          selected:
                                              _selectedEdition?.id == edition.id,
                                          onSelect: edition.isAvailableForCheckout
                                              ? () => setState(
                                                    () => _selectedEdition =
                                                        edition,
                                                  )
                                              : null,
                                        ),
                                      ),
                                  ],
                                ),
                              const SizedBox(height: 18),
                              Text(
                                'Temario del curso (${course.modules.length} módulos · ${course.lessonsCount} lecciones)',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              for (final module in course.modules)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: ExpansionTile(
                                      initiallyExpanded: module.orderIndex == 1,
                                      title: Text(
                                        'Módulo ${module.orderIndex} · ${module.title}',
                                        style: textTheme.titleMedium,
                                      ),
                                      subtitle: Text(
                                        module.description,
                                        style: textTheme.bodySmall,
                                      ),
                                      children: <Widget>[
                                        const Divider(),
                                        for (final lesson in module.lessons)
                                          ListTile(
                                            leading: Icon(
                                              lesson.isPreview
                                                  ? Icons.play_circle_outline_rounded
                                                  : Icons.lock_outline_rounded,
                                              color: lesson.isPreview
                                                  ? AppColors.primary600
                                                  : AppColors.textMuted,
                                              size: 20,
                                            ),
                                            title: Text(
                                              lesson.title,
                                              style: textTheme.bodyMedium,
                                            ),
                                            subtitle: Text(
                                              '${lesson.durationMinutes} min',
                                              style: textTheme.bodySmall,
                                            ),
                                            trailing: lesson.isPreview &&
                                                    lesson.contentMarkdown != null
                                                ? TextButton(
                                                    key: Key(
                                                      'preview_lesson_${lesson.id}',
                                                    ),
                                                    onPressed: () =>
                                                        _openPreviewLesson(
                                                      lesson,
                                                    ),
                                                    child: const Text(
                                                      'Vista previa',
                                                    ),
                                                  )
                                                : null,
                                            onTap: lesson.isPreview &&
                                                    lesson.contentMarkdown != null
                                                ? () =>
                                                    _openPreviewLesson(lesson)
                                                : null,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                    ),
      bottomNavigationBar: course == null
          ? null
          : SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: AppColors.borderDefault),
                  ),
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              MoneyText(
                                cents: course.priceCents,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _selectedEdition != null
                                    ? _selectedEdition!.name
                                    : 'Sin edición disponible',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          key: const Key('course_enroll_button'),
                          onPressed: _selectedEdition != null &&
                                  _selectedEdition!.isAvailableForCheckout
                              ? _openCheckout
                              : null,
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('Matricularme'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildHeroCard(BuildContext context, CourseDetail course) {
    final textTheme = Theme.of(context).textTheme;
    final accent = parseHexColor(course.coverAccent);
    final preview3 = course.threeInstallmentsPreview;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(height: 8, color: accent),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    StatusBadge(label: course.category, tone: StatusTone.neutral),
                    StatusBadge.fromTuple(
                      SpanishLabels.courseLevel(course.level),
                    ),
                    StatusBadge(
                      label: '${course.durationHours} horas',
                      tone: StatusTone.neutral,
                      icon: Icons.schedule_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(course.title, style: textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  course.subtitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(course.description, style: textTheme.bodyMedium),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Profesor: ${course.instructorName}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.payments_outlined,
                          size: 16,
                          color: AppColors.accentTeal,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '3 cuotas de ${formatCentsEs(preview3.installmentAmountsCents.last)} (+5 % recargo)',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.accentTeal,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
}

class _EditionOptionCard extends StatelessWidget {
  const _EditionOptionCard({
    required this.edition,
    required this.selected,
    required this.onSelect,
  });

  final Edition edition;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final available = edition.isAvailableForCheckout;

    return InkWell(
      key: Key('edition_option_${edition.id}'),
      onTap: onSelect,
      borderRadius: BorderRadius.circular(FactoryCampusTheme.cardRadius),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary50 : AppColors.surface,
          borderRadius: BorderRadius.circular(FactoryCampusTheme.cardRadius),
          border: Border.all(
            color: selected ? AppColors.primary600 : AppColors.borderDefault,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: !available
                  ? AppColors.borderStrong
                  : selected
                      ? AppColors.primary600
                      : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          edition.name,
                          style: textTheme.titleMedium?.copyWith(fontSize: 15),
                        ),
                      ),
                      StatusBadge.fromTuple(
                        SpanishLabels.editionStatus(edition.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${edition.code} · ${SpanishLabels.formatIsoDateEs(edition.startDate)} → ${SpanishLabels.formatIsoDateEs(edition.endDate)}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available
                        ? '${edition.availableSeats} de ${edition.capacity} plazas disponibles'
                        : 'No disponible para nuevas matrículas',
                    style: textTheme.bodySmall?.copyWith(
                      color: available
                          ? AppColors.accentTeal
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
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
