import 'package:factory_mobile/core/theme/app_theme.dart';
import 'package:factory_mobile/features/orders/order_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('OrderDetailScreen widget tests', () {
    testWidgets(
        'shows breakdown, pays scheduled installment #3, opens legacy invoice, and exposes NO partial refund UI on Day 0',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: OrderDetailScreen(
            apiClient: api,
            orderId: 'ord_002',
            currentUser: FakeCampusServer.anaUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify exact EUR amounts for ord_002 (599,00 € - 119,80 € + 23,96 € = 503,16 €).
      expect(find.text('FC-ORD-2027-0002'), findsWidgets);
      expect(find.text('599,00\u00A0€'), findsOneWidget);
      expect(find.text('-119,80\u00A0€'), findsOneWidget);
      expect(find.text('23,96\u00A0€'), findsOneWidget);
      expect(find.text('503,16\u00A0€'), findsOneWidget);
      expect(find.text('335,44\u00A0€'), findsOneWidget);
      expect(find.text('Pago parcial'), findsOneWidget);

      // Strictly NO partial refund UI on Día 0.
      expect(find.textContaining('reembolso parcial'), findsNothing);
      expect(find.textContaining('Reembolso parcial'), findsNothing);
      // Student does not see admin full refund button either.
      expect(find.byKey(const Key('admin_full_refund_button')), findsNothing);

      // Pay installment #3.
      final payBtn = find.byKey(const Key('pay_installment_3_button'));
      expect(payBtn, findsOneWidget);
      await tester.ensureVisible(payBtn);
      await tester.tap(payBtn);
      await tester.pumpAndSettle();

      // Order transitions to paid (503,16 € paid) and pay button disappears.
      expect(payBtn, findsNothing);
      expect(find.text('Pagado'), findsWidgets);

      // Open legacy plain-text invoice viewer.
      final invoiceBtn = find.byKey(const Key('view_invoice_button'));
      await tester.ensureVisible(invoiceBtn);
      await tester.tap(invoiceBtn);
      await tester.pumpAndSettle();

      expect(find.text('Factura simplificada'), findsOneWidget);
      final invoiceText = tester.widget<SelectableText>(
        find.byKey(const Key('invoice_raw_text')),
      );
      expect(invoiceText.data, contains('FC-2027-000002'));
      expect(invoiceText.data, contains('IVA (21%): 87,33 EUR'));
    });

    testWidgets('displays full-refund status banner on refunded order',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: OrderDetailScreen(
            apiClient: api,
            orderId: 'ord_003',
            currentUser: FakeCampusServer.anaUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('refund_status_banner')), findsOneWidget);
      expect(
        find.textContaining('Pedido reembolsado totalmente'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Desistimiento dentro de los 14 días'),
        findsOneWidget,
      );
    });
  });
}
