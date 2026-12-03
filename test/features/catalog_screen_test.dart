import 'package:factory_mobile/core/theme/app_theme.dart';
import 'package:factory_mobile/features/catalog/catalog_screen.dart';
import 'package:factory_mobile/features/catalog/checkout_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('Catalog, Course Detail & Checkout widget tests', () {
    testWidgets('renders courses with EUR pricing and filters by category',
        (tester) async {
      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: Scaffold(body: CatalogScreen(apiClient: api)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Arquitectura de APIs en Go en Producción'),
        findsOneWidget,
      );
      expect(find.text('React 19 y TypeScript a Escala'), findsOneWidget);
      expect(find.text('499,00\u00A0€'), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog_cat_Frontend')));
      await tester.pumpAndSettle();

      expect(find.text('React 19 y TypeScript a Escala'), findsOneWidget);
      expect(
        find.text('Arquitectura de APIs en Go en Producción'),
        findsNothing,
      );
    });

    testWidgets('opens course detail, shows syllabus preview, and completes checkout with CAMPUS20 + 3 installments',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: Scaffold(body: CatalogScreen(apiClient: api)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('course_card_crs_react_ts')));
      await tester.pumpAndSettle();

      expect(find.text('Ediciones disponibles'), findsOneWidget);
      expect(find.text('Vista previa'), findsOneWidget);

      // Open Checkout sheet.
      await tester.tap(find.byKey(const Key('course_enroll_button')));
      await tester.pumpAndSettle();

      expect(find.byType(CheckoutSheet), findsOneWidget);

      // Select 3 installments (+5%) and apply CAMPUS20 coupon.
      await tester.tap(find.byKey(const Key('checkout_plan_installments_3')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('checkout_coupon_field')),
        'CAMPUS20',
      );
      await tester.tap(find.byKey(const Key('checkout_apply_coupon_button')));
      await tester.pumpAndSettle();

      // 44900 - 20% (8980) = 35920; +5% (1796) = 37716 -> 377,16 €
      expect(find.text('Cupón CAMPUS20 aplicado'), findsOneWidget);
      expect(find.text('377,16\u00A0€'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('checkout_confirm_button')),
      );
      await tester.tap(find.byKey(const Key('checkout_confirm_button')));
      await tester.pumpAndSettle();

      // SnackBar confirmation after returning from checkout sheet.
      expect(find.textContaining('FC-ORD-2027-0099'), findsOneWidget);
    });
  });
}
