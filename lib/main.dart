import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api.dart';
import 'core/config/app_config.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = FactoryApiClient(baseUrl: AppConfig.apiBaseUrl);
  final authController = AuthController(
    apiClient: apiClient,
    storage: SharedPreferencesSessionStorage(),
  );
  await authController.restoreSession();

  runApp(FactoryCampusApp(authController: authController));
}
