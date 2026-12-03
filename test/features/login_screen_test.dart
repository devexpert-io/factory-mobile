import 'package:factory_mobile/app.dart';
import 'package:factory_mobile/features/auth/auth_controller.dart';
import 'package:factory_mobile/features/auth/session_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('LoginScreen widget tests', () {
    testWidgets('shows 1-tap demo accounts and logs in as Ana · Alumna',
        (tester) async {
      final server = FakeCampusServer();
      final auth = AuthController(
        apiClient: server.createApiClient(),
        storage: InMemorySessionStorage(),
      );

      await tester.pumpWidget(FactoryCampusApp(authController: auth));
      await tester.pumpAndSettle();

      expect(find.text('Factory Campus'), findsOneWidget);
      expect(find.text('Ana · Alumna'), findsOneWidget);
      expect(find.text('Sofía · Certificado 100%'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('demo_account_ana.test@example.com')),
      );
      await tester.tap(
        find.byKey(const Key('demo_account_ana.test@example.com')),
      );
      await tester.pumpAndSettle();

      expect(auth.isAuthenticated, isTrue);
      expect(auth.user?.email, 'ana.test@example.com');
      expect(find.text('Catálogo de cursos'), findsOneWidget);
    });

    testWidgets('logs in as Sofía · Certificado 100% via 1-tap shortcut',
        (tester) async {
      final server = FakeCampusServer();
      final auth = AuthController(
        apiClient: server.createApiClient(),
        storage: InMemorySessionStorage(),
      );

      await tester.pumpWidget(FactoryCampusApp(authController: auth));
      await tester.pumpAndSettle();

      final sofiaFinder =
          find.byKey(const Key('demo_account_sofia.nunez@example.com'));
      await tester.ensureVisible(sofiaFinder);
      await tester.tap(sofiaFinder);
      await tester.pumpAndSettle();

      expect(auth.isAuthenticated, isTrue);
      expect(auth.user?.fullName, 'Sofía Núñez Álvarez');
    });

    testWidgets('shows API error on invalid credentials and opens Register screen',
        (tester) async {
      final server = FakeCampusServer();
      final auth = AuthController(
        apiClient: server.createApiClient(),
        storage: InMemorySessionStorage(),
      );

      await tester.pumpWidget(FactoryCampusApp(authController: auth));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana.test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'WrongPassword!',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Credenciales inválidas.'), findsOneWidget);
      expect(auth.isAuthenticated, isFalse);

      final registerBtn = find.byKey(const Key('go_to_register_button'));
      await tester.ensureVisible(registerBtn);
      await tester.tap(registerBtn);
      await tester.pumpAndSettle();

      expect(find.text('Registro de estudiante'), findsOneWidget);
    });
  });
}
