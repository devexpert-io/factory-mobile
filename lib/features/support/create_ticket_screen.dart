import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({
    super.key,
    required this.apiClient,
  });

  final FactoryApiClient apiClient;

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  TicketCategory _category = TicketCategory.technical;
  TicketPriority _priority = TicketPriority.normal;
  String? _selectedCourseId;
  String? _selectedOrderId;

  List<Course> _courses = const <Course>[];
  List<Order> _orders = const <Order>[];
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadContextOptions();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadContextOptions() async {
    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        widget.apiClient.listCourses(),
        widget.apiClient.listOrders(),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _courses = (results[0] as CourseListResponse).items;
        _orders = (results[1] as OrderListResponse).items;
      });
    } catch (_) {
      // Optional context selectors remain empty if unavailable.
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final created = await widget.apiClient.createTicket(
        subject: _subjectController.text.trim(),
        category: _category,
        priority: _priority,
        courseId: _selectedCourseId,
        orderId: _selectedOrderId,
        message: _messageController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e.message;
        _isSubmitting = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'No se pudo abrir el ticket de soporte.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo ticket de soporte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Cuéntanos en qué podemos ayudarte',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Puedes vincular opcionalmente un curso o un pedido para agilizar la respuesta.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      if (_error != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(
                              FactoryCampusTheme.controlRadius,
                            ),
                            border: Border.all(color: AppColors.dangerBorder),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.dangerText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        key: const Key('ticket_subject_field'),
                        controller: _subjectController,
                        enabled: !_isSubmitting,
                        decoration: const InputDecoration(
                          labelText: 'Asunto',
                          hintText:
                              'Ej. Duda sobre la factura del pedido FC-ORD-2027-0001',
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.length < 4) {
                            return 'El asunto debe tener al menos 4 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: DropdownButtonFormField<TicketCategory>(
                              key: const Key('ticket_category_dropdown'),
                              initialValue: _category,
                              decoration: const InputDecoration(
                                labelText: 'Categoría',
                              ),
                              items: TicketCategory.values
                                  .map(
                                    (c) => DropdownMenuItem<TicketCategory>(
                                      value: c,
                                      child: Text(
                                        SpanishLabels.ticketCategoryLabel(c),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: _isSubmitting
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => _category = value);
                                      }
                                    },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<TicketPriority>(
                              key: const Key('ticket_priority_dropdown'),
                              initialValue: _priority,
                              decoration: const InputDecoration(
                                labelText: 'Prioridad',
                              ),
                              items: TicketPriority.values
                                  .map(
                                    (p) => DropdownMenuItem<TicketPriority>(
                                      value: p,
                                      child: Text(
                                        SpanishLabels.ticketPriority(p).$1,
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: _isSubmitting
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => _priority = value);
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                      if (_courses.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String?>(
                          key: const Key('ticket_course_dropdown'),
                          initialValue: _selectedCourseId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Curso relacionado (opcional)',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Sin curso vinculado'),
                            ),
                            ..._courses.map(
                              (course) => DropdownMenuItem<String?>(
                                value: course.id,
                                child: Text(
                                  course.title,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: _isSubmitting
                              ? null
                              : (value) =>
                                  setState(() => _selectedCourseId = value),
                        ),
                      ],
                      if (_orders.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String?>(
                          key: const Key('ticket_order_dropdown'),
                          initialValue: _selectedOrderId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Pedido relacionado (opcional)',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Sin pedido vinculado'),
                            ),
                            ..._orders.map(
                              (order) => DropdownMenuItem<String?>(
                                value: order.id,
                                child: Text(
                                  '${order.orderNumber} · ${order.courseTitle}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: _isSubmitting
                              ? null
                              : (value) =>
                                  setState(() => _selectedOrderId = value),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('ticket_message_field'),
                        controller: _messageController,
                        enabled: !_isSubmitting,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Mensaje',
                          hintText:
                              'Describe tu duda con el mayor detalle posible…',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.length < 5) {
                            return 'El mensaje debe tener al menos 5 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        key: const Key('create_ticket_submit_button'),
                        onPressed: _isSubmitting ? null : _submit,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Crear ticket'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
