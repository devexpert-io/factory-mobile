import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/config/app_config.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import 'invoice_viewer_dialog.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.apiClient,
    required this.orderId,
    required this.currentUser,
    this.initialOrderNumber,
  });

  final FactoryApiClient apiClient;
  final String orderId;
  final User currentUser;
  final String? initialOrderNumber;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderDetail? _order;
  bool _isLoading = true;
  int? _payingInstallmentNumber;
  bool _isRefunding = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await widget.apiClient.getOrderDetail(widget.orderId);
      if (!mounted) {
        return;
      }
      setState(() {
        _order = detail;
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
        _error = 'No se pudo cargar el detalle del pedido.';
        _isLoading = false;
      });
    }
  }

  Future<void> _payInstallment(PaymentInstallment installment) async {
    final order = _order;
    if (order == null || _payingInstallmentNumber != null) {
      return;
    }

    setState(() => _payingInstallmentNumber = installment.installmentNumber);
    try {
      final updated = await widget.apiClient.payInstallment(
        orderId: order.id,
        installmentNumber: installment.installmentNumber,
        paymentToken: AppConfig.tokenOk,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _order = updated;
        _payingInstallmentNumber = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cuota #${installment.installmentNumber} abonada (${formatCentsEs(installment.amountCents)}).',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _payingInstallmentNumber = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _payingInstallmentNumber = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo procesar el pago de la cuota.')),
      );
    }
  }

  Future<void> _confirmAdminFullRefund() async {
    final order = _order;
    if (order == null || !widget.currentUser.role.isAdmin || !order.canFullRefund) {
      return;
    }
    final reasonController = TextEditingController(
      text: 'Solicitud de baja dentro del plazo de desistimiento',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar reembolso total'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Se reembolsará el importe íntegro cobrado (${formatCentsEs(order.paidCents)}), '
                'se cancelarán las cuotas pendientes y se revocará la matrícula asociada.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Motivo del reembolso',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const Key('confirm_full_refund_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.dangerText,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Ejecutar reembolso total'),
            ),
          ],
        );
      },
    );

    final reason = reasonController.text.trim();
    reasonController.dispose();

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isRefunding = true);
    try {
      final updated = await widget.apiClient.fullRefundOrder(
        orderId: order.id,
        reason: reason,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _order = updated;
        _isRefunding = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reembolso total procesado y matrícula revocada.'),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isRefunding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  void _openInvoice() {
    final order = _order;
    if (order == null || !order.hasInvoice) {
      return;
    }
    InvoiceViewerDialog.show(
      context: context,
      apiClient: widget.apiClient,
      order: order,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          order?.orderNumber ?? widget.initialOrderNumber ?? 'Detalle del pedido',
        ),
      ),
      body: _isLoading
          ? const LoadingView(message: 'Cargando detalles del pedido…')
          : _error != null
              ? ErrorRetryView(message: _error!, onRetry: _loadOrder)
              : order == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      onRefresh: _loadOrder,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 880),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _buildHeaderCard(context, order),
                                const SizedBox(height: 16),
                                _buildFinancialBreakdownCard(context, order),
                                const SizedBox(height: 16),
                                _buildInstallmentsCard(context, order),
                                const SizedBox(height: 16),
                                _buildDocumentsAndRefundCard(context, order),
                                // Seam for Module 3 (M3): partial refund request action slot.
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, OrderDetail order) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    order.orderNumber,
                    style: FactoryCampusTheme.monoStyle.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge.fromTuple(
                  SpanishLabels.orderStatus(order.status),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(order.courseTitle, style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${order.editionName} · ${SpanishLabels.paymentPlanLabel(order.paymentPlan)}',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: <Widget>[
                Text(
                  'Comprador: ${order.buyerName}',
                  style: textTheme.bodySmall,
                ),
                Text(
                  'Fecha: ${SpanishLabels.formatDateTimeEs(order.createdAt)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialBreakdownCard(BuildContext context, OrderDetail order) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Desglose económico', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            _AmountRow(label: 'Subtotal', cents: order.subtotalCents),
            if (order.discountCents > 0) ...<Widget>[
              const SizedBox(height: 8),
              _AmountRow(
                label: order.couponCode != null
                    ? 'Descuento (${order.couponCode})'
                    : 'Descuento',
                cents: -order.discountCents,
                valueColor: AppColors.successText,
              ),
            ],
            if (order.surchargeCents > 0) ...<Widget>[
              const SizedBox(height: 8),
              _AmountRow(
                label: 'Recargo fraccionamiento (+5 %)',
                cents: order.surchargeCents,
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            _AmountRow(
              label: 'Total del pedido',
              cents: order.totalCents,
              bold: true,
            ),
            const SizedBox(height: 8),
            _AmountRow(
              label: 'Importe pagado',
              cents: order.paidCents,
              valueColor: AppColors.accentTeal,
              bold: true,
            ),
            if (order.remainingCents > 0 &&
                order.status != OrderStatus.refunded &&
                order.status != OrderStatus.failed) ...<Widget>[
              const SizedBox(height: 8),
              _AmountRow(
                label: 'Pendiente de cobro',
                cents: order.remainingCents,
                valueColor: AppColors.warningText,
              ),
            ],
            if (order.refundedCents > 0) ...<Widget>[
              const SizedBox(height: 8),
              _AmountRow(
                label: 'Importe reembolsado',
                cents: order.refundedCents,
                valueColor: AppColors.neutralText,
                bold: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInstallmentsCard(BuildContext context, OrderDetail order) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Calendario de cuotas (${order.installments.length})',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (order.installments.isEmpty)
              Text(
                'Este pedido no tiene cuotas registradas.',
                style: textTheme.bodySmall,
              )
            else
              for (var i = 0; i < order.installments.length; i++) ...<Widget>[
                _InstallmentRow(
                  installment: order.installments[i],
                  canPay: order.status == OrderStatus.partiallyPaid &&
                      order.installments[i].status ==
                          InstallmentStatus.scheduled,
                  isPaying: _payingInstallmentNumber ==
                      order.installments[i].installmentNumber,
                  onPay: () => _payInstallment(order.installments[i]),
                ),
                if (i < order.installments.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsAndRefundCard(BuildContext context, OrderDetail order) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Factura y estado de reembolso', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            if (order.hasInvoice)
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Factura simplificada (.txt)',
                          style: textTheme.labelLarge,
                        ),
                        Text(
                          'Nº ${order.invoiceNumber} · IVA 21 % incluido',
                          style: FactoryCampusTheme.monoStyle.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('view_invoice_button'),
                    onPressed: _openInvoice,
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Ver factura'),
                  ),
                ],
              )
            else
              Text(
                'No hay factura generada para pedidos fallidos o pendientes.',
                style: textTheme.bodySmall,
              ),
            if (order.status == OrderStatus.refunded) ...<Widget>[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              Container(
                key: const Key('refund_status_banner'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.neutralBg,
                  borderRadius:
                      BorderRadius.circular(FactoryCampusTheme.controlRadius),
                  border: Border.all(color: AppColors.neutralBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.assignment_return_outlined,
                          size: 18,
                          color: AppColors.neutralText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Pedido reembolsado totalmente (${formatCentsEs(order.refundedCents)})',
                          style: textTheme.labelLarge,
                        ),
                      ],
                    ),
                    if (order.refundReason != null &&
                        order.refundReason!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        'Motivo: ${order.refundReason}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                    if (order.refundedAt != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        'Fecha de reembolso: ${SpanishLabels.formatDateTimeEs(order.refundedAt!)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (widget.currentUser.role.isAdmin &&
                order.canFullRefund) ...<Widget>[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Administración · Reembolso total',
                          style: textTheme.labelLarge,
                        ),
                        Text(
                          'Devuelve ${formatCentsEs(order.refundableCents)} y revoca la matrícula.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    key: const Key('admin_full_refund_button'),
                    onPressed: _isRefunding ? null : _confirmAdminFullRefund,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dangerText,
                      side: const BorderSide(color: AppColors.dangerBorder),
                    ),
                    icon: _isRefunding
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Reembolso total'),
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

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.cents,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final int cents;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              ),
        ),
        MoneyText(
          cents: cents,
          useMonospace: true,
          style: TextStyle(
            fontSize: bold ? 15 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _InstallmentRow extends StatelessWidget {
  const _InstallmentRow({
    required this.installment,
    required this.canPay,
    required this.isPaying,
    required this.onPay,
  });

  final PaymentInstallment installment;
  final bool canPay;
  final bool isPaying;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Text(
            '#${installment.installmentNumber}',
            style: FactoryCampusTheme.monoStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  MoneyText(
                    cents: installment.amountCents,
                    useMonospace: true,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  StatusBadge.fromTuple(
                    SpanishLabels.installmentStatus(installment.status),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                installment.paidAt != null
                    ? 'Vencimiento ${SpanishLabels.formatIsoDateEs(installment.dueDate)} · Pagada el ${SpanishLabels.formatDateEs(installment.paidAt!)}'
                    : 'Vencimiento: ${SpanishLabels.formatIsoDateEs(installment.dueDate)}',
                style: textTheme.bodySmall,
              ),
              if (installment.paymentReference != null)
                Text(
                  'Ref: ${installment.paymentReference}',
                  style: FactoryCampusTheme.monoStyle.copyWith(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        if (canPay) ...<Widget>[
          const SizedBox(width: 10),
          FilledButton(
            key: Key('pay_installment_${installment.installmentNumber}_button'),
            onPressed: isPaying ? null : onPay,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: isPaying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Pagar cuota'),
          ),
        ],
      ],
    );
  }
}
