import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/state_views.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/home_shell.dart';

/// Root Material 3 application for Factory Campus mobile & web companion.
class FactoryCampusApp extends StatelessWidget {
  const FactoryCampusApp({
    super.key,
    required this.authController,
    this.initialTabIndex = 0,
  });

  final AuthController authController;
  final int initialTabIndex;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Factory Campus',
      debugShowCheckedModeBanner: false,
      theme: FactoryCampusTheme.build(),
      home: ListenableBuilder(
        listenable: authController,
        builder: (context, _) {
          if (authController.isRestoring) {
            return const Scaffold(
              body: LoadingView(message: 'Restaurando tu sesión…'),
            );
          }
          if (!authController.isAuthenticated) {
            return LoginScreen(authController: authController);
          }
          return HomeShell(
            authController: authController,
            initialIndex: initialTabIndex,
          );
        },
      ),
    );
  }
}
