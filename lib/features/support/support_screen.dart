import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'create_ticket_screen.dart';
import 'ticket_detail_screen.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({
    super.key,
    required this.apiClient,
    required this.currentUser,
  });

  final FactoryApiClient apiClient;
  final User currentUser;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  TicketStatus? _statusFilter;
  List<SupportTicket> _tickets = const <SupportTicket>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response =
          await widget.apiClient.listTickets(status: _statusFilter);
      if (!mounted) {
        return;
      }
      setState(() {
        _tickets = response.items;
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
        _error = 'No se pudieron cargar los tickets de soporte.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateTicket() async {
    final created = await Navigator.of(context).push<SupportTicketDetail>(
      MaterialPageRoute<SupportTicketDetail>(
        builder: (_) => CreateTicketScreen(apiClient: widget.apiClient),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket ${created.ticketNumber} abierto correctamente.'),
        ),
      );
      await _loadTickets();
    }
  }

  Future<void> _openTicketDetail(SupportTicket ticket) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TicketDetailScreen(
          apiClient: widget.apiClient,
          ticketId: ticket.id,
          currentUser: widget.currentUser,
          initialTitle: ticket.ticketNumber,
        ),
      ),
    );
    if (mounted) {
      await _loadTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _loadTickets,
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
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('Soporte', style: textTheme.headlineMedium),
                                const SizedBox(height: 4),
                                Text(
                                  widget.currentUser.role.isStaff
                                      ? 'Gestiona las consultas del alumnado y responde desde el equipo.'
                                      : 'Abre incidencias técnicas o de facturación y sigue el hilo con el equipo.',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            key: const Key('new_ticket_button'),
                            onPressed: _openCreateTicket,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Nuevo ticket'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: <Widget>[
                            ChoiceChip(
                              label: const Text('Todos'),
                              selected: _statusFilter == null,
                              onSelected: (_) {
                                setState(() => _statusFilter = null);
                                _loadTickets();
                              },
                            ),
                            const SizedBox(width: 8),
                            for (final status in TicketStatus.values) ...<Widget>[
                              ChoiceChip(
                                label:
                                    Text(SpanishLabels.ticketStatus(status).$1),
                                selected: _statusFilter == status,
                                onSelected: (selected) {
                                  setState(() {
                                    _statusFilter = selected ? status : null;
                                  });
                                  _loadTickets();
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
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
              child: LoadingView(message: 'Cargando tickets de soporte…'),
            )
          else if (_error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorRetryView(message: _error!, onRetry: _loadTickets),
            )
          else if (_tickets.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.support_agent_outlined,
                title: 'No hay tickets de soporte',
                subtitle:
                    '¿Tienes alguna duda sobre un curso, cuota o certificado? Abre un ticket y te responderemos aquí.',
                action: FilledButton.icon(
                  onPressed: _openCreateTicket,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Crear primer ticket'),
                ),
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
                        for (var i = 0; i < _tickets.length; i++) ...<Widget>[
                          _TicketCard(
                            ticket: _tickets[i],
                            onTap: () => _openTicketDetail(_tickets[i]),
                          ),
                          if (i < _tickets.length - 1)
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

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.onTap,
  });

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: Key('ticket_card_${ticket.id}'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FactoryCampusTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      ticket.ticketNumber,
                      style: FactoryCampusTheme.monoStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary700,
                      ),
                    ),
                  ),
                  StatusBadge.fromTuple(
                    SpanishLabels.ticketStatus(ticket.status),
                  ),
                  const SizedBox(width: 6),
                  StatusBadge.fromTuple(
                    SpanishLabels.ticketPriority(ticket.priority),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(ticket.subject, style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Text(
                    '${SpanishLabels.ticketCategoryLabel(ticket.category)} · ${ticket.authorName}',
                    style: textTheme.bodySmall,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${ticket.messagesCount}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    SpanishLabels.formatDateEs(ticket.updatedAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
