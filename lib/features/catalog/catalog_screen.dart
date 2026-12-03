import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'course_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.apiClient,
    this.onNavigateToCampus,
    this.onNavigateToOrders,
  });

  final FactoryApiClient apiClient;
  final VoidCallback? onNavigateToCampus;
  final VoidCallback? onNavigateToOrders;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const List<String> _categories = <String>[
    'Backend',
    'Frontend',
    'Mobile',
    'Calidad',
    'DevOps',
    'Datos',
  ];

  final _searchController = TextEditingController();
  String? _selectedCategory;
  CourseLevel? _selectedLevel;

  List<Course> _courses = const <Course>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await widget.apiClient.listCourses(
        query: _searchController.text,
        category: _selectedCategory,
        level: _selectedLevel,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _courses = response.items;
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
        _error = 'Error inesperado al cargar el catálogo.';
        _isLoading = false;
      });
    }
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedLevel = null;
    });
    _loadCourses();
  }

  void _openCourse(Course course) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailScreen(
          apiClient: widget.apiClient,
          courseId: course.id,
          initialTitle: course.title,
          onCheckoutSuccess: (CheckoutResponse result) {
            widget.onNavigateToCampus?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasFilters = _searchController.text.trim().isNotEmpty ||
        _selectedCategory != null ||
        _selectedLevel != null;

    return RefreshIndicator(
      onRefresh: _loadCourses,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final crossAxisCount = maxWidth >= 1040
              ? 3
              : maxWidth >= 680
                  ? 2
                  : 1;

          return CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Catálogo de cursos', style: textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Formación técnica práctica con ediciones guiadas, código real y certificado verificable.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  key: const Key('catalog_search_field'),
                                  controller: _searchController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) => _loadCourses(),
                                  decoration: InputDecoration(
                                    hintText: 'Buscar por título, tema o tecnología…',
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 20,
                                    ),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(
                                            tooltip: 'Limpiar búsqueda',
                                            onPressed: () {
                                              _searchController.clear();
                                              _loadCourses();
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton(
                                key: const Key('catalog_search_button'),
                                onPressed: _loadCourses,
                                child: const Text('Buscar'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: <Widget>[
                                FilterChip(
                                  key: const Key('catalog_cat_all'),
                                  label: const Text('Todas'),
                                  selected: _selectedCategory == null,
                                  onSelected: (_) {
                                    setState(() => _selectedCategory = null);
                                    _loadCourses();
                                  },
                                ),
                                const SizedBox(width: 8),
                                for (final category in _categories) ...<Widget>[
                                  FilterChip(
                                    key: Key('catalog_cat_$category'),
                                    label: Text(category),
                                    selected: _selectedCategory == category,
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedCategory =
                                            selected ? category : null;
                                      });
                                      _loadCourses();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              ChoiceChip(
                                key: const Key('catalog_level_all'),
                                label: const Text('Todos los niveles'),
                                selected: _selectedLevel == null,
                                onSelected: (_) {
                                  setState(() => _selectedLevel = null);
                                  _loadCourses();
                                },
                              ),
                              for (final level in CourseLevel.values)
                                ChoiceChip(
                                  key: Key('catalog_level_${level.apiValue}'),
                                  label: Text(SpanishLabels.courseLevel(level).$1),
                                  selected: _selectedLevel == level,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedLevel = selected ? level : null;
                                    });
                                    _loadCourses();
                                  },
                                ),
                              if (hasFilters)
                                TextButton.icon(
                                  onPressed: _clearFilters,
                                  icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                                  label: const Text('Limpiar filtros'),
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
                  child: LoadingView(message: 'Cargando catálogo de cursos…'),
                )
              else if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorRetryView(
                    message: _error!,
                    onRetry: _loadCourses,
                  ),
                )
              else if (_courses.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: 'No hay cursos con esos filtros',
                    subtitle:
                        'Prueba a cambiar la búsqueda o eliminar alguno de los filtros activos.',
                    action: OutlinedButton(
                      onPressed: _clearFilters,
                      child: const Text('Ver todos los cursos'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: crossAxisCount == 1
                            ? Column(
                                children: <Widget>[
                                  for (var i = 0; i < _courses.length; i++) ...<Widget>[
                                    _CourseCard(
                                      course: _courses[i],
                                      onTap: () => _openCourse(_courses[i]),
                                    ),
                                    if (i < _courses.length - 1)
                                      const SizedBox(height: 14),
                                  ],
                                ],
                              )
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _courses.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  mainAxisExtent: 318,
                                ),
                                itemBuilder: (context, index) => _CourseCard(
                                  course: _courses[index],
                                  onTap: () => _openCourse(_courses[index]),
                                ),
                              ),
                      ),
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

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.onTap,
  });

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = parseHexColor(course.coverAccent);
    final installmentPreview = course.threeInstallmentsPreview;

    return Card(
      key: Key('course_card_${course.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(height: 6, color: accent),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(
                            FactoryCampusTheme.pillRadius,
                          ),
                        ),
                        child: Text(
                          course.category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.fromTuple(
                        SpanishLabels.courseLevel(course.level),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${course.durationHours} h',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    course.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${course.instructorName} · ${course.lessonsCount} lecciones',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (course.nextEdition != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppColors.accentTeal,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${course.nextEdition!.name} · ${SpanishLabels.formatIsoDateEs(course.nextEdition!.startDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.accentTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            MoneyText(
                              cents: course.priceCents,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'o 3 cuotas de ${formatCentsEs(installmentPreview.installmentAmountsCents.last)} (+5 %)',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary50,
                          foregroundColor: AppColors.primary700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        child: const Text('Ver curso'),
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
