import 'package:factory_mobile/core/theme/app_theme.dart';
import 'package:factory_mobile/features/support/support_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('Support screens widget tests', () {
    testWidgets('lists tickets, opens thread with staff distinction, and posts a reply',
        (tester) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: Scaffold(
            body: SupportScreen(
              apiClient: api,
              currentUser: FakeCampusServer.anaUser,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FC-TKT-0001'), findsOneWidget);
      expect(
        find.text('Duda sobre pool de conexiones SQLite en tests paralelos'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('ticket_card_tkt_001')));
      await tester.pumpAndSettle();

      expect(find.text('Equipo Factory Campus'), findsOneWidget);
      expect(
        find.textContaining('Usa WAL y busy_timeout=5000'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('ticket_reply_field')),
        '¡Gracias Nino! Ya funcionan los tests en paralelo.',
      );
      await tester.tap(find.byKey(const Key('ticket_send_reply_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('¡Gracias Nino! Ya funcionan los tests en paralelo.'),
        findsOneWidget,
      );
    });

    testWidgets('creates a new support ticket and refreshes list',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: Scaffold(
            body: SupportScreen(
              apiClient: api,
              currentUser: FakeCampusServer.anaUser,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('new_ticket_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('ticket_subject_field')),
        'Consulta sobre factura simplificada',
      );
      await tester.enterText(
        find.byKey(const Key('ticket_message_field')),
        'Hola equipo, ¿el desglose de IVA ya viene incluido en el .txt?',
      );

      final submitBtn = find.byKey(const Key('create_ticket_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('FC-TKT-0099'), findsOneWidget);
      expect(
        find.text('Consulta sobre factura simplificada'),
        findsOneWidget,
      );
    });
  });
}
