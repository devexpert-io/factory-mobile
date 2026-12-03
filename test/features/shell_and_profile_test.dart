import 'package:factory_mobile/app.dart';
import 'package:factory_mobile/core/api/api.dart';
import 'package:factory_mobile/features/auth/auth_controller.dart';
import 'package:factory_mobile/features/auth/session_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('Responsive HomeShell & ProfileScreen widget tests', () {
    testWidgets('uses NavigationBar on mobile (<720px) and logs out from Profile',
        (tester) async {
      tester.view.physicalSize = const Size(400, 840);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient(
        initialTokens: const AuthTokens(
          accessToken: 'jwt_ana',
          refreshToken: 'rt_ana_00000000001',
        ),
      );
      final auth = AuthController(
        apiClient: api,
        storage: InMemorySessionStorage(),
        initialUser: FakeCampusServer.anaUser,
      );

      await tester.pumpWidget(
        FactoryCampusApp(authController: auth, initialTabIndex: 4),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_navigation_bar')), findsOneWidget);
      expect(find.byKey(const Key('home_navigation_rail')), findsNothing);
      expect(find.text('Ana García López'), findsOneWidget);
      expect(find.text('ana.test@example.com'), findsOneWidget);

      final logoutBtn = find.byKey(const Key('profile_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      expect(auth.isAuthenticated, isFalse);
      expect(find.text('Inicia sesión en tu campus'), findsOneWidget);
    });

    testWidgets('uses NavigationRail on wide/web viewports (>=720px)',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final auth = AuthController(
        apiClient: server.createApiClient(),
        storage: InMemorySessionStorage(),
        initialUser: FakeCampusServer.anaUser,
      );

      await tester.pumpWidget(FactoryCampusApp(authController: auth));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_navigation_rail')), findsOneWidget);
      expect(find.byKey(const Key('home_navigation_bar')), findsNothing);
      expect(find.text('Catálogo de cursos'), findsOneWidget);
    });
  });
}
