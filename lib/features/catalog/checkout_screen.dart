import 'package:material_ui/material_ui.dart';

import '../../core/api/api.dart';
import '../../core/config/app_config.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/status_badge.dart';

/// In-app checkout flow (bottom sheet / screen):
/// - 1-pay vs 3-installments (+5% surcharge)
/// - Live coupon validation via `POST /api/v1/coupons/validate`
/// - Simulated gateway token (`tok_ok` / `tok_decline`)
class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.apiClient,
    required this.course,
    required this.edition,
  });

  final FactoryApiClient apiClient;
  final Course course;
  final Edition edition;

  static Future<CheckoutResponse?> show({
    required BuildContext context,
    required FactoryApiClient apiClient,
    required Course course,
    required Edition edition,
  }) {
    return showModalBottomSheet<CheckoutResponse>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: CheckoutSheet(
          apiClient: apiClient,
          course: course,
          edition: edition,
        ),
      ),
    );
  }

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _couponController = TextEditingController();
  PaymentPlan _paymentPlan = PaymentPlan.single;
  String _paymentToken = AppConfig.tokenOk;

  CouponValidationResponse? _validation;
  bool _isValidating = false;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  PricingBreakdown get _effectiveBreakdown {
    final validated = _validation;
    if (validated != null && validated.valid) {
      return PricingBreakdown(
        subtotalCents: validated.subtotalCents,
        discountCents: validated.discountCents,
        surchargeCents: validated.surchargeCents,
        totalCents: validated.totalCents,
        installmentAmountsCents: validated.installmentAmountsCents,
        currency: validated.currency,
      );
    }
    return computePricingBreakdown(
      subtotalCents: widget.course.priceCents,
      paymentPlan: _paymentPlan,
    );
  }

  Future<void> _validateCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      setState(() => _validation = null);
      return;
    }

    setState(() {
      _isValidating = true;
      _submitError = null;
    });

    try {
      final result = await widget.apiClient.validateCoupon(
        courseId: widget.course.id,
        paymentPlan: _paymentPlan,
        couponCode: code,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _validation = result;
        _isValidating = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _validation = null;
        _submitError = e.message;
        _isValidating = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isValidating = false;
        _submitError = 'No se pudo validar el cupón en este momento.';
      });
    }
  }

  Future<void> _onPlanChanged(PaymentPlan plan) async {
    if (_paymentPlan == plan) {
      return;
    }
    setState(() {
      _paymentPlan = plan;
      _submitError = null;
    });
    if (_couponController.text.trim().isNotEmpty) {
      await _validateCoupon();
    } else {
      setState(() => _validation = null);
    }
  }

  Future<void> _confirmCheckout() async {
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final appliedCoupon =
        (_validation != null && _validation!.valid)
            ? _validation!.couponCode
            : (_couponController.text.trim().isNotEmpty
                ? _couponController.text.trim().toUpperCase()
                : null);

    try {
      final response = await widget.apiClient.checkoutOrder(
        courseId: widget.course.id,
        editionId: widget.edition.id,
        paymentPlan: _paymentPlan,
        couponCode: appliedCoupon,
        paymentToken: _paymentToken,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(response);
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitError = e.message;
        _isSubmitting = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitError = 'Error al procesar el checkout. Inténtalo de nuevo.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final breakdown = _effectiveBreakdown;

    return SafeArea(
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Finalizar matrícula', style: textTheme.titleLarge),
                      Text(
                        '${widget.course.title} · ${widget.edition.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  onPressed:
                      _isSubmitting ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('Modalidad de pago', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _PlanTile(
                          key: const Key('checkout_plan_single'),
                          title: 'Pago único',
                          subtitle: 'Sin recargo',
                          selected: _paymentPlan == PaymentPlan.single,
                          onTap: () => _onPlanChanged(PaymentPlan.single),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PlanTile(
                          key: const Key('checkout_plan_installments_3'),
                          title: '3 cuotas',
                          subtitle: '+5 % recargo',
                          selected: _paymentPlan == PaymentPlan.installments3,
                          onTap: () =>
                              _onPlanChanged(PaymentPlan.installments3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Cupón de descuento', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('checkout_coupon_field'),
                          controller: _couponController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Ej. CAMPUS20 o BIENVENIDA50',
                            prefixIcon: Icon(
                              Icons.confirmation_number_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        key: const Key('checkout_apply_coupon_button'),
                        onPressed: _isValidating ? null : _validateCoupon,
                        child: _isValidating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Aplicar'),
                      ),
                    ],
                  ),
                  if (_validation != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        StatusBadge(
                          label: _validation!.valid
                              ? 'Cupón ${_validation!.couponCode} aplicado'
                              : 'Cupón no válido',
                          tone: _validation!.valid
                              ? StatusTone.success
                              : StatusTone.danger,
                        ),
                        if (!_validation!.valid &&
                            _validation!.reason != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _validation!.reason!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.dangerText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  Card(
                    color: AppColors.canvas,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text('Desglose en EUR', style: textTheme.titleMedium),
                          const SizedBox(height: 12),
                          _BreakdownRow(
                            label: 'Subtotal del curso',
                            cents: breakdown.subtotalCents,
                          ),
                          if (breakdown.discountCents > 0) ...<Widget>[
                            const SizedBox(height: 6),
                            _BreakdownRow(
                              label:
                                  'Descuento (${_validation?.couponCode ?? 'cupón'})',
                              cents: -breakdown.discountCents,
                              valueColor: AppColors.successText,
                            ),
                          ],
                          if (breakdown.surchargeCents > 0) ...<Widget>[
                            const SizedBox(height: 6),
                            _BreakdownRow(
                              label: 'Recargo fraccionamiento (+5 %)',
                              cents: breakdown.surchargeCents,
                            ),
                          ],
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Total del pedido',
                                style: textTheme.titleMedium,
                              ),
                              MoneyText(
                                key: const Key('checkout_total_amount'),
                                cents: breakdown.totalCents,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _paymentPlan == PaymentPlan.single
                                ? 'Se cobrará 1 pago único hoy de ${formatCentsEs(breakdown.firstInstallmentCents)}.'
                                : 'Calendario: 1.ª cuota hoy (${formatCentsEs(breakdown.installmentAmountsCents[0])}), '
                                    '2.ª en 30 días (${formatCentsEs(breakdown.installmentAmountsCents[1])}) y '
                                    '3.ª en 60 días (${formatCentsEs(breakdown.installmentAmountsCents[2])}).',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Pasarela simulada (entorno demo)',
                      style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        key: const Key('checkout_token_ok'),
                        label: const Text('Tarjeta válida · tok_ok'),
                        selected: _paymentToken == AppConfig.tokenOk,
                        onSelected: (_) =>
                            setState(() => _paymentToken = AppConfig.tokenOk),
                      ),
                      ChoiceChip(
                        key: const Key('checkout_token_decline'),
                        label: const Text('Tarjeta rechazada · tok_decline'),
                        selected: _paymentToken == AppConfig.tokenDecline,
                        onSelected: (_) => setState(
                          () => _paymentToken = AppConfig.tokenDecline,
                        ),
                      ),
                    ],
                  ),
                  if (_submitError != null) ...<Widget>[
                    const SizedBox(height: 14),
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
                        _submitError!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.dangerText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const Key('checkout_confirm_button'),
                    onPressed: _isSubmitting ? null : _confirmCheckout,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Confirmar matrícula · Pagar hoy ${formatCentsEs(breakdown.firstInstallmentCents)}',
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(FactoryCampusTheme.controlRadius),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary50 : AppColors.surface,
          borderRadius: BorderRadius.circular(FactoryCampusTheme.controlRadius),
          border: Border.all(
            color: selected ? AppColors.primary600 : AppColors.borderStrong,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary700 : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.cents,
    this.valueColor,
  });

  final String label;
  final int cents;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        MoneyText(
          cents: cents,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
