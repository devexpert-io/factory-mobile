import 'dart:io';

import 'package:factory_mobile/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatCentsEs', () {
    test('formats standard EUR cent amounts with Spanish locale', () {
      expect(formatCentsEs(0), '0,00\u00A0€');
      expect(formatCentsEs(5), '0,05\u00A0€');
      expect(formatCentsEs(99700), '997,00\u00A0€');
      expect(formatCentsEs(49900), '499,00\u00A0€');
      expect(formatCentsEs(50316), '503,16\u00A0€');
      expect(formatCentsEs(16772), '167,72\u00A0€');
    });

    test('formats thousands and millions with dot grouping', () {
      expect(formatCentsEs(100000), '1.000,00\u00A0€');
      expect(formatCentsEs(129950), '1.299,50\u00A0€');
      expect(formatCentsEs(100000000), '1.000.000,00\u00A0€');
    });

    test('formats negative cents and supports regular ASCII space option', () {
      expect(formatCentsEs(-5000), '-50,00\u00A0€');
      expect(formatCentsEs(-11980), '-119,80\u00A0€');
      expect(formatCentsEs(99700, nonBreakingSpace: false), '997,00 €');
    });
  });

  group('strict integer cents invariants', () {
    test('parseStrictCents accepts integers and rejects doubles or strings', () {
      expect(parseStrictCents(49900, 'price_cents'), 49900);
      expect(parseStrictCents(0, 'discount_cents'), 0);

      expect(
        () => parseStrictCents(499.0, 'price_cents'),
        throwsFormatException,
      );
      expect(
        () => parseStrictCents(499.5, 'price_cents'),
        throwsFormatException,
      );
      expect(
        () => parseStrictCents('49900', 'price_cents'),
        throwsFormatException,
      );
      expect(
        () => parseStrictCents(null, 'price_cents'),
        throwsFormatException,
      );
      expect(parseNullableStrictCents(null, 'optional_cents'), isNull);
    });

    test('lib/core/money contains zero Flutter or material_ui imports', () {
      final moneyDir = Directory('lib/core/money');
      expect(moneyDir.existsSync(), isTrue);

      final dartFiles = moneyDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();
      expect(dartFiles, isNotEmpty);

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          content.contains('package:flutter'),
          isFalse,
          reason: '${file.path} must remain pure Dart (no package:flutter).',
        );
        expect(
          content.contains('package:material_ui'),
          isFalse,
          reason:
              '${file.path} must remain pure Dart (no package:material_ui).',
        );
      }
    });
  });

  group('coupon discounts and 3-installment +5% pricing arithmetic', () {
    test('calculates percentage and fixed_cents coupon discounts accurately', () {
      expect(
        calculateDiscountCents(
          subtotalCents: 59900,
          discountType: DiscountType.percentage,
          discountValue: 20,
        ),
        11980,
      );
      expect(
        calculateDiscountCents(
          subtotalCents: 999,
          discountType: DiscountType.percentage,
          discountValue: 15,
        ),
        149,
      );
      expect(
        calculateDiscountCents(
          subtotalCents: 49900,
          discountType: DiscountType.fixedCents,
          discountValue: 5000,
        ),
        5000,
      );
      // Fixed discount cannot exceed subtotal.
      expect(
        calculateDiscountCents(
          subtotalCents: 3000,
          discountType: DiscountType.fixedCents,
          discountValue: 5000,
        ),
        3000,
      );
    });

    test('calculates +5% surcharge with integer half-up rounding', () {
      expect(
        calculateInstallmentSurchargeCents(
          netAfterDiscountCents: 47920,
          paymentPlan: PaymentPlan.single,
        ),
        0,
      );
      expect(
        calculateInstallmentSurchargeCents(
          netAfterDiscountCents: 47920,
          paymentPlan: PaymentPlan.installments3,
        ),
        2396,
      );
      // Half-up boundary: 10 * 5 = 50 -> (50 + 50) ~/ 100 = 1; 9 * 5 = 45 -> 0.
      expect(
        calculateInstallmentSurchargeCents(
          netAfterDiscountCents: 10,
          paymentPlan: PaymentPlan.installments3,
        ),
        1,
      );
      expect(
        calculateInstallmentSurchargeCents(
          netAfterDiscountCents: 9,
          paymentPlan: PaymentPlan.installments3,
        ),
        0,
      );
    });

    test('splits 3 installments preserving exact total sum for remainders 0, 1, 2', () {
      expect(
        splitInstallments(
          totalCents: 50316,
          paymentPlan: PaymentPlan.installments3,
        ),
        <int>[16772, 16772, 16772],
      );
      expect(
        splitInstallments(
          totalCents: 10000,
          paymentPlan: PaymentPlan.installments3,
        ),
        <int>[3334, 3333, 3333],
      );
      expect(
        splitInstallments(
          totalCents: 10001,
          paymentPlan: PaymentPlan.installments3,
        ),
        <int>[3335, 3333, 3333],
      );
      expect(
        splitInstallments(
          totalCents: 49900,
          paymentPlan: PaymentPlan.single,
        ),
        <int>[49900],
      );
    });

    test('matches canonical seed order ord_002 and E2E scenario crs_react_ts + CAMPUS20', () {
      // Seed ord_002: crs_testing_ci (59900) + CAMPUS20 (20%) + installments_3
      final ord002 = computePricingBreakdown(
        subtotalCents: 59900,
        paymentPlan: PaymentPlan.installments3,
        discountType: DiscountType.percentage,
        discountValue: 20,
      );
      expect(ord002.discountCents, 11980);
      expect(ord002.surchargeCents, 2396);
      expect(ord002.totalCents, 50316);
      expect(ord002.installmentAmountsCents, <int>[16772, 16772, 16772]);
      expect(ord002.satisfiesInvariants, isTrue);

      // E2E flow #4: crs_react_ts (44900) + CAMPUS20 (20%) + installments_3
      final reactCheckout = computePricingBreakdown(
        subtotalCents: 44900,
        paymentPlan: PaymentPlan.installments3,
        discountType: DiscountType.percentage,
        discountValue: 20,
      );
      expect(reactCheckout.discountCents, 8980);
      expect(reactCheckout.surchargeCents, 1796);
      expect(reactCheckout.totalCents, 37716);
      expect(reactCheckout.installmentAmountsCents, <int>[12572, 12572, 12572]);
      expect(reactCheckout.satisfiesInvariants, isTrue);
    });

    test('computes Spanish 21% included VAT matching seeded legacy invoices', () {
      final inv1 = VatBreakdown.fromGrossTotalCents(49900);
      expect(inv1.subtotalBaseCents, 41240);
      expect(inv1.vatCents, 8660);
      expect(inv1.subtotalBaseCents + inv1.vatCents, 49900);

      final inv2 = VatBreakdown.fromGrossTotalCents(50316);
      expect(inv2.subtotalBaseCents, 41583);
      expect(inv2.vatCents, 8733);

      final inv3 = VatBreakdown.fromGrossTotalCents(44900);
      expect(inv3.subtotalBaseCents, 37107);
      expect(inv3.vatCents, 7793);

      final inv4 = VatBreakdown.fromGrossTotalCents(23920);
      expect(inv4.subtotalBaseCents, 19769);
      expect(inv4.vatCents, 4151);
    });
  });
}
