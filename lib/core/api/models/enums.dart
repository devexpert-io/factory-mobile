export '../../money/pricing.dart' show DiscountType, PaymentPlan;

/// User role aligned with OpenAPI `UserRole`.
enum UserRole {
  student('student'),
  instructor('instructor'),
  admin('admin');

  const UserRole(this.apiValue);
  final String apiValue;

  bool get isStaff => this == UserRole.instructor || this == UserRole.admin;
  bool get isAdmin => this == UserRole.admin;

  static UserRole fromApi(String value) => _parseEnum(UserRole.values, value, 'UserRole');
}

/// Course difficulty level aligned with OpenAPI `CourseLevel`.
enum CourseLevel {
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced');

  const CourseLevel(this.apiValue);
  final String apiValue;

  static CourseLevel fromApi(String value) =>
      _parseEnum(CourseLevel.values, value, 'CourseLevel');
}

/// Edition lifecycle status aligned with OpenAPI `EditionStatus`.
enum EditionStatus {
  upcoming('upcoming'),
  active('active'),
  completed('completed'),
  archived('archived');

  const EditionStatus(this.apiValue);
  final String apiValue;

  bool get isEnrollable => this == EditionStatus.upcoming || this == EditionStatus.active;

  static EditionStatus fromApi(String value) =>
      _parseEnum(EditionStatus.values, value, 'EditionStatus');
}

/// Enrollment lifecycle status aligned with OpenAPI `EnrollmentStatus`.
enum EnrollmentStatus {
  active('active'),
  completed('completed'),
  revoked('revoked');

  const EnrollmentStatus(this.apiValue);
  final String apiValue;

  static EnrollmentStatus fromApi(String value) =>
      _parseEnum(EnrollmentStatus.values, value, 'EnrollmentStatus');
}

/// Order payment status aligned with OpenAPI `OrderStatus`.
enum OrderStatus {
  pending('pending'),
  paid('paid'),
  partiallyPaid('partially_paid'),
  failed('failed'),
  refunded('refunded');

  const OrderStatus(this.apiValue);
  final String apiValue;

  static OrderStatus fromApi(String value) =>
      _parseEnum(OrderStatus.values, value, 'OrderStatus');
}

/// Payment installment status aligned with OpenAPI `InstallmentStatus`.
enum InstallmentStatus {
  scheduled('scheduled'),
  paid('paid'),
  cancelled('cancelled'),
  refunded('refunded');

  const InstallmentStatus(this.apiValue);
  final String apiValue;

  static InstallmentStatus fromApi(String value) =>
      _parseEnum(InstallmentStatus.values, value, 'InstallmentStatus');
}

/// Support ticket category aligned with OpenAPI `TicketCategory`.
enum TicketCategory {
  billing('billing'),
  technical('technical'),
  content('content'),
  certificate('certificate'),
  other('other');

  const TicketCategory(this.apiValue);
  final String apiValue;

  static TicketCategory fromApi(String value) =>
      _parseEnum(TicketCategory.values, value, 'TicketCategory');
}

/// Support ticket status aligned with OpenAPI `TicketStatus`.
enum TicketStatus {
  open('open'),
  inProgress('in_progress'),
  resolved('resolved'),
  closed('closed');

  const TicketStatus(this.apiValue);
  final String apiValue;

  static TicketStatus fromApi(String value) =>
      _parseEnum(TicketStatus.values, value, 'TicketStatus');
}

/// Support ticket priority aligned with OpenAPI `TicketPriority`.
enum TicketPriority {
  low('low'),
  normal('normal'),
  high('high');

  const TicketPriority(this.apiValue);
  final String apiValue;

  static TicketPriority fromApi(String value) =>
      _parseEnum(TicketPriority.values, value, 'TicketPriority');
}

T _parseEnum<T extends Enum>(List<T> values, String raw, String typeName) {
  for (final value in values) {
    final apiValue = switch (value) {
      UserRole r => r.apiValue,
      CourseLevel l => l.apiValue,
      EditionStatus e => e.apiValue,
      EnrollmentStatus e => e.apiValue,
      OrderStatus o => o.apiValue,
      InstallmentStatus i => i.apiValue,
      TicketCategory c => c.apiValue,
      TicketStatus s => s.apiValue,
      TicketPriority p => p.apiValue,
      _ => value.name,
    };
    if (apiValue == raw) {
      return value;
    }
  }
  throw FormatException('Unknown $typeName value: "$raw"');
}
