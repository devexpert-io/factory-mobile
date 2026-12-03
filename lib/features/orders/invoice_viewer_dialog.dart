import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/state_views.dart';

/// Displays the plain-text sequential receipt returned by
/// `GET /api/v1/orders/{orderId}/invoice` (`internal/legacy/invoicing/`).
class InvoiceViewerDialog extends StatefulWidget {
  const InvoiceViewerDialog({
    super.key,
    required this.apiClient,
    required this.order,
  });

  final FactoryApiClient apiClient;
  final Order order;

  static Future<void> show({
    required BuildContext context,
    required FactoryApiClient apiClient,
    required Order order,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => InvoiceViewerDialog(
        apiClient: apiClient,
        order: order,
      ),
    );
  }

  @override
  State<InvoiceViewerDialog> createState() => _InvoiceViewerDialogState();
}

class _InvoiceViewerDialogState extends State<InvoiceViewerDialog> {
  LegacyInvoice? _invoice;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
  }

  Future<void> _loadInvoice() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final invoice = await widget.apiClient.getOrderInvoice(
        widget.order.id,
        order: widget.order,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _invoice = invoice;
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
        _error = 'No se pudo cargar la factura del pedido.';
        _isLoading = false;
      });
    }
  }

  Future<void> _copyInvoice() async {
    final raw = _invoice?.rawText;
    if (raw == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: raw));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Factura copiada al portapapeles.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final invoice = _invoice;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primary600,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Factura simplificada',
                          style: textTheme.titleLarge,
                        ),
                        Text(
                          invoice?.invoiceNumber ??
                              widget.order.invoiceNumber ??
                              widget.order.orderNumber,
                          style: FactoryCampusTheme.monoStyle.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (invoice != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius:
                        BorderRadius.circular(FactoryCampusTheme.controlRadius),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: <Widget>[
                      _VatMetric(
                        label: 'Base imponible',
                        cents: invoice.subtotalBaseCents,
                      ),
                      _VatMetric(
                        label: 'IVA (${invoice.vatRatePercent} %)',
                        cents: invoice.vatCents,
                      ),
                      _VatMetric(
                        label: 'Total',
                        cents: invoice.totalCents,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const LoadingView(message: 'Descargando factura (.txt)…')
                    : _error != null
                        ? ErrorRetryView(
                            message: _error!,
                            onRetry: _loadInvoice,
                          )
                        : Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.canvas,
                              borderRadius: BorderRadius.circular(
                                FactoryCampusTheme.controlRadius,
                              ),
                              border:
                                  Border.all(color: AppColors.borderDefault),
                            ),
                            child: SingleChildScrollView(
                              child: SelectableText(
                                invoice?.rawText ?? '',
                                key: const Key('invoice_raw_text'),
                                style: FactoryCampusTheme.monoStyle.copyWith(
                                  fontSize: 12.5,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: invoice != null ? _copyInvoice : null,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copiar texto'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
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

class _VatMetric extends StatelessWidget {
  const _VatMetric({
    required this.label,
    required this.cents,
    this.bold = false,
  });

  final String label;
  final int cents;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        MoneyText(
          cents: cents,
          useMonospace: true,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
