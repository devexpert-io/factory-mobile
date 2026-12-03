/// Application runtime configuration and synthetic demo presets.
class AppConfig {
  AppConfig._();

  /// Base URL for `factory-api`. Override with:
  /// `--dart-define=API_BASE_URL=http://localhost:8080`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  /// Documented synthetic demo password shared by all seeded local accounts.
  static const String demoPassword = String.fromEnvironment(
    'DEMO_PASSWORD',
    defaultValue: 'DemoCampus2027!',
  );

  /// Deterministic payment gateway tokens.
  static const String tokenOk = 'tok_ok';
  static const String tokenDecline = 'tok_decline';
}

/// Synthetic local demo account shortcut shown on the Login screen.
class DemoAccount {
  const DemoAccount({
    required this.label,
    required this.subtitle,
    required this.email,
    required this.roleHint,
    required this.initials,
  });

  final String label;
  final String subtitle;
  final String email;
  final String roleHint;
  final String initials;
}

const List<DemoAccount> kDemoAccounts = <DemoAccount>[
  DemoAccount(
    label: 'Ana · Alumna',
    subtitle: 'Progreso 78 % · Pedido en 3 cuotas',
    email: 'ana.test@example.com',
    roleHint: 'student',
    initials: 'AG',
  ),
  DemoAccount(
    label: 'Sofía · Certificado 100%',
    subtitle: 'Curso SQL completado · Certificado UTF-8',
    email: 'sofia.nunez@example.com',
    roleHint: 'student',
    initials: 'SN',
  ),
  DemoAccount(
    label: 'Nino · Profesor',
    subtitle: 'Soporte técnico y gestión de tickets',
    email: 'nino.test@example.com',
    roleHint: 'instructor',
    initials: 'NR',
  ),
  DemoAccount(
    label: 'Elena · Admin',
    subtitle: 'Pedidos globales y reembolso total',
    email: 'admin@factory-campus.example',
    roleHint: 'admin',
    initials: 'EV',
  ),
];
