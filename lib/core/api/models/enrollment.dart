import 'enums.dart';

/// Student enrollment summary aligned with OpenAPI `EnrollmentSummary`.
class Enrollment {
  const Enrollment({
    required this.id,
    required this.userId,
    required this.studentName,
    required this.courseId,
    required this.courseSlug,
    required this.courseTitle,
    required this.courseAccent,
    required this.editionId,
    required this.editionName,
    required this.orderId,
    required this.status,
    required this.progressPercent,
    required this.completedLessons,
    required this.totalLessons,
    required this.certificateAvailable,
    required this.enrolledAt,
    this.completedAt,
    this.revokedAt,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      studentName: json['student_name'] as String,
      courseId: json['course_id'] as String,
      courseSlug: json['course_slug'] as String,
      courseTitle: json['course_title'] as String,
      courseAccent: json['course_accent'] as String,
      editionId: json['edition_id'] as String,
      editionName: json['edition_name'] as String,
      orderId: json['order_id'] as String,
      status: EnrollmentStatus.fromApi(json['status'] as String),
      progressPercent: json['progress_percent'] as int,
      completedLessons: json['completed_lessons'] as int,
      totalLessons: json['total_lessons'] as int,
      certificateAvailable: json['certificate_available'] as bool,
      enrolledAt: DateTime.parse(json['enrolled_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      revokedAt: json['revoked_at'] != null
          ? DateTime.parse(json['revoked_at'] as String)
          : null,
    );
  }

  final String id;
  final String userId;
  final String studentName;
  final String courseId;
  final String courseSlug;
  final String courseTitle;
  final String courseAccent;
  final String editionId;
  final String editionName;
  final String orderId;
  final EnrollmentStatus status;
  final int progressPercent;
  final int completedLessons;
  final int totalLessons;
  final bool certificateAvailable;
  final DateTime enrolledAt;
  final DateTime? completedAt;
  final DateTime? revokedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'student_name': studentName,
        'course_id': courseId,
        'course_slug': courseSlug,
        'course_title': courseTitle,
        'course_accent': courseAccent,
        'edition_id': editionId,
        'edition_name': editionName,
        'order_id': orderId,
        'status': status.apiValue,
        'progress_percent': progressPercent,
        'completed_lessons': completedLessons,
        'total_lessons': totalLessons,
        'certificate_available': certificateAvailable,
        'enrolled_at': enrolledAt.toUtc().toIso8601String(),
        'completed_at': completedAt?.toUtc().toIso8601String(),
        'revoked_at': revokedAt?.toUtc().toIso8601String(),
      };
}

/// Lesson inside an enrollment player aligned with OpenAPI `EnrollmentLessonItem`.
class EnrollmentLessonItem {
  const EnrollmentLessonItem({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.contentMarkdown,
    required this.durationMinutes,
    required this.orderIndex,
    required this.completed,
    this.completedAt,
  });

  factory EnrollmentLessonItem.fromJson(Map<String, dynamic> json) {
    return EnrollmentLessonItem(
      id: json['id'] as String,
      moduleId: json['module_id'] as String,
      title: json['title'] as String,
      contentMarkdown: json['content_markdown'] as String,
      durationMinutes: json['duration_minutes'] as int,
      orderIndex: json['order_index'] as int,
      completed: json['completed'] as bool,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  final String id;
  final String moduleId;
  final String title;
  final String contentMarkdown;
  final int durationMinutes;
  final int orderIndex;
  final bool completed;
  final DateTime? completedAt;

  EnrollmentLessonItem copyWith({
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return EnrollmentLessonItem(
      id: id,
      moduleId: moduleId,
      title: title,
      contentMarkdown: contentMarkdown,
      durationMinutes: durationMinutes,
      orderIndex: orderIndex,
      completed: completed ?? this.completed,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'module_id': moduleId,
        'title': title,
        'content_markdown': contentMarkdown,
        'duration_minutes': durationMinutes,
        'order_index': orderIndex,
        'completed': completed,
        'completed_at': completedAt?.toUtc().toIso8601String(),
      };
}

/// Module inside an enrollment player aligned with OpenAPI `EnrollmentModuleItem`.
class EnrollmentModuleItem {
  const EnrollmentModuleItem({
    required this.id,
    required this.title,
    required this.description,
    required this.orderIndex,
    required this.lessons,
  });

  factory EnrollmentModuleItem.fromJson(Map<String, dynamic> json) {
    final rawLessons = json['lessons'] as List<dynamic>;
    return EnrollmentModuleItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      orderIndex: json['order_index'] as int,
      lessons: rawLessons
          .map(
            (item) =>
                EnrollmentLessonItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final String description;
  final int orderIndex;
  final List<EnrollmentLessonItem> lessons;

  int get completedCount => lessons.where((l) => l.completed).length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'order_index': orderIndex,
        'lessons': lessons.map((l) => l.toJson()).toList(growable: false),
      };
}

/// Full enrollment detail with modules & lessons aligned with OpenAPI `EnrollmentDetail`.
class EnrollmentDetail extends Enrollment {
  const EnrollmentDetail({
    required super.id,
    required super.userId,
    required super.studentName,
    required super.courseId,
    required super.courseSlug,
    required super.courseTitle,
    required super.courseAccent,
    required super.editionId,
    required super.editionName,
    required super.orderId,
    required super.status,
    required super.progressPercent,
    required super.completedLessons,
    required super.totalLessons,
    required super.certificateAvailable,
    required super.enrolledAt,
    super.completedAt,
    super.revokedAt,
    required this.modules,
  });

  factory EnrollmentDetail.fromJson(Map<String, dynamic> json) {
    final base = Enrollment.fromJson(json);
    final rawModules = json['modules'] as List<dynamic>;
    return EnrollmentDetail(
      id: base.id,
      userId: base.userId,
      studentName: base.studentName,
      courseId: base.courseId,
      courseSlug: base.courseSlug,
      courseTitle: base.courseTitle,
      courseAccent: base.courseAccent,
      editionId: base.editionId,
      editionName: base.editionName,
      orderId: base.orderId,
      status: base.status,
      progressPercent: base.progressPercent,
      completedLessons: base.completedLessons,
      totalLessons: base.totalLessons,
      certificateAvailable: base.certificateAvailable,
      enrolledAt: base.enrolledAt,
      completedAt: base.completedAt,
      revokedAt: base.revokedAt,
      modules: rawModules
          .map(
            (item) =>
                EnrollmentModuleItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final List<EnrollmentModuleItem> modules;

  EnrollmentDetail applyProgressUpdate(LessonProgressResponse response) {
    final updatedModules = modules
        .map(
          (module) => EnrollmentModuleItem(
            id: module.id,
            title: module.title,
            description: module.description,
            orderIndex: module.orderIndex,
            lessons: module.lessons
                .map(
                  (lesson) => lesson.id == response.lessonId
                      ? lesson.copyWith(
                          completed: response.completed,
                          completedAt: response.completedAt,
                          clearCompletedAt: response.completedAt == null,
                        )
                      : lesson,
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false);

    return EnrollmentDetail(
      id: id,
      userId: userId,
      studentName: studentName,
      courseId: courseId,
      courseSlug: courseSlug,
      courseTitle: courseTitle,
      courseAccent: courseAccent,
      editionId: editionId,
      editionName: editionName,
      orderId: orderId,
      status: response.enrollmentStatus,
      progressPercent: response.progressPercent,
      completedLessons: response.completedLessons,
      totalLessons: response.totalLessons,
      certificateAvailable: response.certificateAvailable,
      enrolledAt: enrolledAt,
      completedAt: response.enrollmentStatus == EnrollmentStatus.completed
          ? (completedAt ?? response.completedAt ?? DateTime.now().toUtc())
          : null,
      revokedAt: revokedAt,
      modules: updatedModules,
    );
  }

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        ...super.toJson(),
        'modules': modules.map((m) => m.toJson()).toList(growable: false),
      };
}

/// Lesson completion mutation response aligned with OpenAPI `LessonProgressResponse`.
class LessonProgressResponse {
  const LessonProgressResponse({
    required this.enrollmentId,
    required this.lessonId,
    required this.completed,
    this.completedAt,
    required this.progressPercent,
    required this.completedLessons,
    required this.totalLessons,
    required this.enrollmentStatus,
    required this.certificateAvailable,
  });

  factory LessonProgressResponse.fromJson(Map<String, dynamic> json) {
    return LessonProgressResponse(
      enrollmentId: json['enrollment_id'] as String,
      lessonId: json['lesson_id'] as String,
      completed: json['completed'] as bool,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      progressPercent: json['progress_percent'] as int,
      completedLessons: json['completed_lessons'] as int,
      totalLessons: json['total_lessons'] as int,
      enrollmentStatus:
          EnrollmentStatus.fromApi(json['enrollment_status'] as String),
      certificateAvailable: json['certificate_available'] as bool,
    );
  }

  final String enrollmentId;
  final String lessonId;
  final bool completed;
  final DateTime? completedAt;
  final int progressPercent;
  final int completedLessons;
  final int totalLessons;
  final EnrollmentStatus enrollmentStatus;
  final bool certificateAvailable;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enrollment_id': enrollmentId,
        'lesson_id': lessonId,
        'completed': completed,
        'completed_at': completedAt?.toUtc().toIso8601String(),
        'progress_percent': progressPercent,
        'completed_lessons': completedLessons,
        'total_lessons': totalLessons,
        'enrollment_status': enrollmentStatus.apiValue,
        'certificate_available': certificateAvailable,
      };
}

/// Enrollment list response aligned with OpenAPI `EnrollmentListResponse`.
class EnrollmentListResponse {
  const EnrollmentListResponse({required this.items, required this.total});

  factory EnrollmentListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return EnrollmentListResponse(
      items: rawItems
          .map((item) => Enrollment.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      total: json['total'] as int,
    );
  }

  final List<Enrollment> items;
  final int total;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((e) => e.toJson()).toList(growable: false),
        'total': total,
      };
}
