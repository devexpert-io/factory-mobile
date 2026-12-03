import 'enums.dart';

/// Threaded support message aligned with OpenAPI `TicketMessage`.
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.body,
    required this.isStaff,
    required this.createdAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      authorId: json['author_id'] as String,
      authorName: json['author_name'] as String,
      authorRole: UserRole.fromApi(json['author_role'] as String),
      body: json['body'] as String,
      isStaff: json['is_staff'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String ticketId;
  final String authorId;
  final String authorName;
  final UserRole authorRole;
  final String body;
  final bool isStaff;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'ticket_id': ticketId,
        'author_id': authorId,
        'author_name': authorName,
        'author_role': authorRole.apiValue,
        'body': body,
        'is_staff': isStaff,
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}

/// Support ticket summary aligned with OpenAPI `TicketSummary`.
class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.userId,
    required this.authorName,
    this.courseId,
    this.orderId,
    required this.subject,
    required this.category,
    required this.status,
    required this.priority,
    required this.messagesCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] as String,
      ticketNumber: json['ticket_number'] as String,
      userId: json['user_id'] as String,
      authorName: json['author_name'] as String,
      courseId: json['course_id'] as String?,
      orderId: json['order_id'] as String?,
      subject: json['subject'] as String,
      category: TicketCategory.fromApi(json['category'] as String),
      status: TicketStatus.fromApi(json['status'] as String),
      priority: TicketPriority.fromApi(json['priority'] as String),
      messagesCount: json['messages_count'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String ticketNumber;
  final String userId;
  final String authorName;
  final String? courseId;
  final String? orderId;
  final String subject;
  final TicketCategory category;
  final TicketStatus status;
  final TicketPriority priority;
  final int messagesCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'ticket_number': ticketNumber,
        'user_id': userId,
        'author_name': authorName,
        'course_id': courseId,
        'order_id': orderId,
        'subject': subject,
        'category': category.apiValue,
        'status': status.apiValue,
        'priority': priority.apiValue,
        'messages_count': messagesCount,
        'created_at': createdAt.toUtc().toIso8601String(),
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };
}

/// Full support ticket with threaded messages aligned with OpenAPI `TicketDetail`.
class SupportTicketDetail extends SupportTicket {
  const SupportTicketDetail({
    required super.id,
    required super.ticketNumber,
    required super.userId,
    required super.authorName,
    super.courseId,
    super.orderId,
    required super.subject,
    required super.category,
    required super.status,
    required super.priority,
    required super.messagesCount,
    required super.createdAt,
    required super.updatedAt,
    required this.messages,
  });

  factory SupportTicketDetail.fromJson(Map<String, dynamic> json) {
    final base = SupportTicket.fromJson(json);
    final rawMessages = json['messages'] as List<dynamic>;
    return SupportTicketDetail(
      id: base.id,
      ticketNumber: base.ticketNumber,
      userId: base.userId,
      authorName: base.authorName,
      courseId: base.courseId,
      orderId: base.orderId,
      subject: base.subject,
      category: base.category,
      status: base.status,
      priority: base.priority,
      messagesCount: base.messagesCount,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      messages: rawMessages
          .map(
            (item) => SupportMessage.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final List<SupportMessage> messages;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        ...super.toJson(),
        'messages': messages.map((m) => m.toJson()).toList(growable: false),
      };
}

/// Support ticket list response aligned with OpenAPI `TicketListResponse`.
class TicketListResponse {
  const TicketListResponse({required this.items, required this.total});

  factory TicketListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return TicketListResponse(
      items: rawItems
          .map((item) => SupportTicket.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      total: json['total'] as int,
    );
  }

  final List<SupportTicket> items;
  final int total;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((t) => t.toJson()).toList(growable: false),
        'total': total,
      };
}
