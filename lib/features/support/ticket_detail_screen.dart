import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({
    super.key,
    required this.apiClient,
    required this.ticketId,
    required this.currentUser,
    this.initialTitle,
  });

  final FactoryApiClient apiClient;
  final String ticketId;
  final User currentUser;
  final String? initialTitle;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _replyController = TextEditingController();
  SupportTicketDetail? _ticket;
  bool _isLoading = true;
  bool _isSending = false;
  bool _isUpdatingStatus = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadTicket() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await widget.apiClient.getTicketDetail(widget.ticketId);
      if (!mounted) {
        return;
      }
      setState(() {
        _ticket = detail;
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
        _error = 'No se pudo cargar el detalle del ticket.';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty || _isSending) {
      return;
    }

    setState(() => _isSending = true);
    try {
      await widget.apiClient.createTicketMessage(
        ticketId: widget.ticketId,
        body: text,
      );
      _replyController.clear();
      await _loadTicket();
      if (mounted) {
        setState(() => _isSending = false);
      }
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo enviar la respuesta.')),
      );
    }
  }

  Future<void> _updateTicketStatus(TicketStatus newStatus) async {
    if (_isUpdatingStatus) {
      return;
    }
    setState(() => _isUpdatingStatus = true);
    try {
      await widget.apiClient.updateTicket(
        ticketId: widget.ticketId,
        status: newStatus,
      );
      await _loadTicket();
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isUpdatingStatus = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(ticket?.ticketNumber ?? widget.initialTitle ?? 'Ticket'),
      ),
      body: _isLoading
          ? const LoadingView(message: 'Cargando conversación…')
          : _error != null
              ? ErrorRetryView(message: _error!, onRetry: _loadTicket)
              : ticket == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: <Widget>[
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _loadTicket,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 880),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      _buildTicketHeader(context, ticket),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Hilo de conversación (${ticket.messages.length})',
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      for (final msg in ticket.messages)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: _MessageCard(message: msg),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (ticket.status != TicketStatus.closed)
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              border: Border(
                                top: BorderSide(color: AppColors.borderDefault),
                              ),
                            ),
                            child: SafeArea(
                              top: false,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 880),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[
                                      Expanded(
                                        child: TextField(
                                          key: const Key('ticket_reply_field'),
                                          controller: _replyController,
                                          enabled: !_isSending,
                                          minLines: 1,
                                          maxLines: 4,
                                          decoration: const InputDecoration(
                                            hintText:
                                                'Escribe una respuesta al hilo…',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      FilledButton.icon(
                                        key: const Key(
                                          'ticket_send_reply_button',
                                        ),
                                        onPressed:
                                            _isSending ? null : _sendReply,
                                        icon: _isSending
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.send_rounded,
                                                size: 18,
                                              ),
                                        label: const Text('Enviar'),
                                      ),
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

  Widget _buildTicketHeader(BuildContext context, SupportTicketDetail ticket) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  ticket.ticketNumber,
                  style: FactoryCampusTheme.monoStyle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary700,
                  ),
                ),
                StatusBadge.fromTuple(
                  SpanishLabels.ticketStatus(ticket.status),
                ),
                StatusBadge.fromTuple(
                  SpanishLabels.ticketPriority(ticket.priority),
                ),
                StatusBadge(
                  label: SpanishLabels.ticketCategoryLabel(ticket.category),
                  tone: StatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(ticket.subject, style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Abierto por ${ticket.authorName} · ${SpanishLabels.formatDateTimeEs(ticket.createdAt)}',
              style: textTheme.bodySmall,
            ),
            if (ticket.courseId != null || ticket.orderId != null) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  if (ticket.courseId != null)
                    StatusBadge(
                      label: 'Curso: ${ticket.courseId}',
                      tone: StatusTone.info,
                      icon: Icons.menu_book_outlined,
                    ),
                  if (ticket.orderId != null)
                    StatusBadge(
                      label: 'Pedido: ${ticket.orderId}',
                      tone: StatusTone.neutral,
                      icon: Icons.receipt_long_outlined,
                    ),
                ],
              ),
            ],
            if (widget.currentUser.role.isStaff) ...<Widget>[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(),
              ),
              Row(
                children: <Widget>[
                  Text('Estado (Staff):', style: textTheme.labelLarge),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final status in TicketStatus.values)
                          ChoiceChip(
                            label: Text(SpanishLabels.ticketStatus(status).$1),
                            selected: ticket.status == status,
                            onSelected: _isUpdatingStatus
                                ? null
                                : (_) => _updateTicketStatus(status),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isStaff = message.isStaff;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isStaff ? AppColors.primary50 : AppColors.surface,
        borderRadius: BorderRadius.circular(FactoryCampusTheme.cardRadius),
        border: Border.all(
          color: isStaff ? AppColors.infoBorder : AppColors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      message.authorName,
                      style: textTheme.labelLarge,
                    ),
                    if (isStaff)
                      const StatusBadge(
                        label: 'Equipo Factory Campus',
                        tone: StatusTone.info,
                      ),
                  ],
                ),
              ),
              Text(
                SpanishLabels.formatDateTimeEs(message.createdAt),
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message.body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
