import 'package:factory_mobile/core/theme/app_theme.dart';
import 'package:factory_mobile/features/learning/course_player_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api_server.dart';

void main() {
  group('CoursePlayerScreen widget tests', () {
    testWidgets(
        'renders Markdown lesson, toggles completion to 100% and unlocks certificate button',
        (tester) async {
      tester.view.physicalSize = const Size(1100, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final server = FakeCampusServer();
      final api = server.createApiClient();

      await tester.pumpWidget(
        MaterialApp(
          theme: FactoryCampusTheme.build(),
          home: CoursePlayerScreen(
            apiClient: api,
            enrollmentId: 'enr_001',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Auto-selects the first incomplete lesson (les_go_1_2) at 50% progress.
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('Transacciones SQLite en modo WAL'), findsWidgets);
      expect(find.text('SQLite WAL'), findsOneWidget);
      expect(find.byKey(const Key('view_certificate_button')), findsNothing);

      // Mark lesson as completed -> reaches 100% and unlocks certificate.
      await tester.ensureVisible(
        find.byKey(const Key('toggle_lesson_completed_button')),
      );
      await tester.tap(find.byKey(const Key('toggle_lesson_completed_button')));
      await tester.pumpAndSettle();

      expect(find.text('100 %'), findsOneWidget);
      expect(find.byKey(const Key('view_certificate_button')), findsOneWidget);
    });

    testWidgets(
        'displays UTF-8 completion certificate preserving Sofía Núñez Álvarez accents',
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
          home: CoursePlayerScreen(
            apiClient: api,
            enrollmentId: 'enr_004',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('100 %'), findsOneWidget);
      expect(find.byKey(const Key('view_certificate_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('view_certificate_button')));
      await tester.pumpAndSettle();

      expect(find.text('Certificado de finalización'), findsOneWidget);
      final certWidget = tester.widget<SelectableText>(
        find.byKey(const Key('certificate_content_text')),
      );
      expect(certWidget.data, contains('Sofía Núñez Álvarez'));
      expect(certWidget.data, contains('FC-CERT-enr_004'));
    });
  });
}
