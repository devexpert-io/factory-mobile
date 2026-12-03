import 'money_format.dart';

/// Supported checkout payment plans aligned with OpenAPI `PaymentPlan`.
enum PaymentPlan {
  single('single'),
  installments3('installments_3');

  const PaymentPlan(this.apiValue);

  final String apiValue;

  static PaymentPlan fromApi(String value) {
    for (final plan in PaymentPlan.values) {
      if (plan.apiValue == value) {
        return plan;
      }
    }
    throw FormatException('Unknown PaymentPlan: "$value"');
  }
}

/// Supported coupon discount types aligned with OpenAPI `DiscountType`.
enum DiscountType {
  percentage('percentage'),
  fixedCents('fixed_cents');

  const DiscountType(this.apiValue);

  final String apiValue;

  static DiscountType fromApi(String value) {
    for (final type in DiscountType.values) {
      if (type.apiValue == value) {
        return type;
      }
    }
    throw FormatException('Unknown DiscountType: "$value"');
  }
}

/// Exact integer-cent pricing breakdown for a course purchase.
class PricingBreakdown {
  const PricingBreakdown({
    required this.subtotalCents,
    required this.discountCents,
    required this.surchargeCents,
    required this.totalCents,
    required this.installmentAmountsCents,
    this.currency = 'EUR',
  });

  final int subtotalCents;
  final int discountCents;
  final int surchargeCents;
  final int totalCents;
  final List<int> installmentAmountsCents;
  final String currency;

  int get netAfterDiscountCents => subtotalCents - discountCents;

  int get firstInstallmentCents =>
      installmentAmountsCents.isEmpty ? 0 : installmentAmountsCents.first;

  /// Verifies all core Factory Campus monetary invariants.
  bool get satisfiesInvariants {
    if (subtotalCents < 0 ||
        discountCents < 0 ||
        surchargeCents < 0 ||
        totalCents < 0) {
      return false;
    }
    if (discountCents > subtotalCents) {
      return false;
    }
    if (subtotalCents - discountCents + surchargeCents != totalCents) {
      return false;
    }
    final installmentSum = installmentAmountsCents.fold<int>(
      0,
      (sum, amount) => sum + amount,
    );
    return installmentSum == totalCents;
  }
}

/// Spanish 21% included VAT breakdown matching `internal/legacy/invoicing/`.
class VatBreakdown {
  const VatBreakdown({
    required this.subtotalBaseCents,
    required this.vatCents,
    required this.totalCents,
    this.vatRatePercent = 21,
  });

  /// Computes included 21% Spanish VAT from a gross EUR total in integer cents.
  ///
  /// Formula:
  /// - `subtotalBaseCents = (totalCents * 100 + 60) ~/ 121`
  /// - `vatCents = totalCents - subtotalBaseCents`
  /// Invariant: `subtotalBaseCents + vatCents == totalCents`.
  factory VatBreakdown.fromGrossTotalCents(int totalCents) {
    assertNonNegativeCents(totalCents, 'totalCents');
    final baseCents = (totalCents * 100 + 60) ~/ 121;
    final vatCents = totalCents - baseCents;
    return VatBreakdown(
      subtotalBaseCents: baseCents,
      vatCents: vatCents,
      totalCents: totalCents,
    );
  }

  final int subtotalBaseCents;
  final int vatCents;
  final int totalCents;
  final int vatRatePercent;
}

/// Calculates coupon discount in integer cents.
///
/// - `percentage`: `(subtotalCents * discountValue) ~/ 100` (integer floor)
/// - `fixedCents`: `min(discountValue, subtotalCents)`
int calculateDiscountCents({
  required int subtotalCents,
  required DiscountType discountType,
  required int discountValue,
}) {
  assertNonNegativeCents(subtotalCents, 'subtotalCents');
  if (discountValue <= 0) {
    throw ArgumentError.value(
      discountValue,
      'discountValue',
      'Discount value must be positive.',
    );
  }

  switch (discountType) {
    case DiscountType.percentage:
      if (discountValue > 100) {
        throw ArgumentError.value(
          discountValue,
          'discountValue',
          'Percentage discount cannot exceed 100.',
        );
      }
      return (subtotalCents * discountValue) ~/ 100;
    case DiscountType.fixedCents:
      return discountValue < subtotalCents ? discountValue : subtotalCents;
  }
}

/// Calculates the installment financing surcharge in integer cents.
///
/// - `single`: `0`
/// - `installments3`: +5% over `netAfterDiscountCents` using integer half-up:
///   `(netAfterDiscountCents * 5 + 50) ~/ 100`.
int calculateInstallmentSurchargeCents({
  required int netAfterDiscountCents,
  required PaymentPlan paymentPlan,
}) {
  assertNonNegativeCents(netAfterDiscountCents, 'netAfterDiscountCents');
  switch (paymentPlan) {
    case PaymentPlan.single:
      return 0;
    case PaymentPlan.installments3:
      return (netAfterDiscountCents * 5 + 50) ~/ 100;
  }
}

/// Splits `totalCents` into exact integer installments summing to `totalCents`.
///
/// - `single`: `[totalCents]`
/// - `installments3`: `[base + rem, base, base]` where `base = totalCents ~/ 3`
///   and `rem = totalCents % 3` (installment 1 absorbs 0, 1, or 2 residual cents).
List<int> splitInstallments({
  required int totalCents,
  required PaymentPlan paymentPlan,
}) {
  assertNonNegativeCents(totalCents, 'totalCents');
  switch (paymentPlan) {
    case PaymentPlan.single:
      return <int>[totalCents];
    case PaymentPlan.installments3:
      final base = totalCents ~/ 3;
      final remainder = totalCents % 3;
      return <int>[base + remainder, base, base];
  }
}

/// Computes the complete integer-cent checkout breakdown locally (preview).
PricingBreakdown computePricingBreakdown({
  required int subtotalCents,
  required PaymentPlan paymentPlan,
  DiscountType? discountType,
  int? discountValue,
}) {
  assertNonNegativeCents(subtotalCents, 'subtotalCents');

  final discountCents = (discountType != null && discountValue != null)
      ? calculateDiscountCents(
          subtotalCents: subtotalCents,
          discountType: discountType,
          discountValue: discountValue,
        )
      : 0;

  final netAfterDiscount = subtotalCents - discountCents;
  final surchargeCents = calculateInstallmentSurchargeCents(
    netAfterDiscountCents: netAfterDiscount,
    paymentPlan: paymentPlan,
  );
  final totalCents = netAfterDiscount + surchargeCents;
  final installments = splitInstallments(
    totalCents: totalCents,
    paymentPlan: paymentPlan,
  );

  return PricingBreakdown(
    subtotalCents: subtotalCents,
    discountCents: discountCents,
    surchargeCents: surchargeCents,
    totalCents: totalCents,
    installmentAmountsCents: installments,
  );
}
