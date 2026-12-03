import '../../money/money.dart';
import 'enums.dart';

/// Course cohort / edition aligned with OpenAPI `Edition`.
class Edition {
  const Edition({
    required this.id,
    required this.courseId,
    required this.code,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.capacity,
    required this.enrolledCount,
    required this.status,
  });

  factory Edition.fromJson(Map<String, dynamic> json) {
    return Edition(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      capacity: json['capacity'] as int,
      enrolledCount: json['enrolled_count'] as int,
      status: EditionStatus.fromApi(json['status'] as String),
    );
  }

  final String id;
  final String courseId;
  final String code;
  final String name;
  final String startDate;
  final String endDate;
  final int capacity;
  final int enrolledCount;
  final EditionStatus status;

  int get availableSeats =>
      capacity > enrolledCount ? capacity - enrolledCount : 0;

  bool get isAvailableForCheckout =>
      status.isEnrollable && availableSeats > 0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'course_id': courseId,
        'code': code,
        'name': name,
        'start_date': startDate,
        'end_date': endDate,
        'capacity': capacity,
        'enrolled_count': enrolledCount,
        'status': status.apiValue,
      };
}

/// Course syllabus lesson aligned with OpenAPI `LessonSummary`.
class Lesson {
  const Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.durationMinutes,
    required this.orderIndex,
    required this.isPreview,
    this.contentMarkdown,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      moduleId: json['module_id'] as String,
      title: json['title'] as String,
      durationMinutes: json['duration_minutes'] as int,
      orderIndex: json['order_index'] as int,
      isPreview: json['is_preview'] as bool,
      contentMarkdown: json['content_markdown'] as String?,
    );
  }

  final String id;
  final String moduleId;
  final String title;
  final int durationMinutes;
  final int orderIndex;
  final bool isPreview;
  final String? contentMarkdown;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'module_id': moduleId,
        'title': title,
        'duration_minutes': durationMinutes,
        'order_index': orderIndex,
        'is_preview': isPreview,
        'content_markdown': contentMarkdown,
      };
}

/// Course syllabus module aligned with OpenAPI `CourseModule`.
class CourseModule {
  const CourseModule({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.orderIndex,
    required this.lessons,
  });

  factory CourseModule.fromJson(Map<String, dynamic> json) {
    final rawLessons = json['lessons'] as List<dynamic>;
    return CourseModule(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      orderIndex: json['order_index'] as int,
      lessons: rawLessons
          .map((item) => Lesson.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final String id;
  final String courseId;
  final String title;
  final String description;
  final int orderIndex;
  final List<Lesson> lessons;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'course_id': courseId,
        'title': title,
        'description': description,
        'order_index': orderIndex,
        'lessons': lessons.map((l) => l.toJson()).toList(growable: false),
      };
}

/// Course summary aligned with OpenAPI `CourseSummary`.
class Course {
  const Course({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.level,
    required this.category,
    required this.instructorId,
    required this.instructorName,
    required this.priceCents,
    required this.currency,
    required this.durationHours,
    required this.coverAccent,
    required this.published,
    required this.lessonsCount,
    this.nextEdition,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final rawNextEdition = json['next_edition'];
    return Course(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      description: json['description'] as String,
      level: CourseLevel.fromApi(json['level'] as String),
      category: json['category'] as String,
      instructorId: json['instructor_id'] as String,
      instructorName: json['instructor_name'] as String,
      priceCents: parseStrictCents(json['price_cents'], 'price_cents'),
      currency: json['currency'] as String,
      durationHours: json['duration_hours'] as int,
      coverAccent: json['cover_accent'] as String,
      published: json['published'] as bool,
      lessonsCount: json['lessons_count'] as int,
      nextEdition: rawNextEdition is Map<String, dynamic>
          ? Edition.fromJson(rawNextEdition)
          : null,
    );
  }

  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String description;
  final CourseLevel level;
  final String category;
  final String instructorId;
  final String instructorName;
  final int priceCents;
  final String currency;
  final int durationHours;
  final String coverAccent;
  final bool published;
  final int lessonsCount;
  final Edition? nextEdition;

  /// Preview of 3-installment pricing (+5% surcharge) without coupon.
  PricingBreakdown get threeInstallmentsPreview => computePricingBreakdown(
        subtotalCents: priceCents,
        paymentPlan: PaymentPlan.installments3,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'slug': slug,
        'title': title,
        'subtitle': subtitle,
        'description': description,
        'level': level.apiValue,
        'category': category,
        'instructor_id': instructorId,
        'instructor_name': instructorName,
        'price_cents': priceCents,
        'currency': currency,
        'duration_hours': durationHours,
        'cover_accent': coverAccent,
        'published': published,
        'lessons_count': lessonsCount,
        'next_edition': nextEdition?.toJson(),
      };
}

/// Full course detail aligned with OpenAPI `CourseDetail`.
class CourseDetail extends Course {
  const CourseDetail({
    required super.id,
    required super.slug,
    required super.title,
    required super.subtitle,
    required super.description,
    required super.level,
    required super.category,
    required super.instructorId,
    required super.instructorName,
    required super.priceCents,
    required super.currency,
    required super.durationHours,
    required super.coverAccent,
    required super.published,
    required super.lessonsCount,
    super.nextEdition,
    required this.editions,
    required this.modules,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) {
    final base = Course.fromJson(json);
    final rawEditions = json['editions'] as List<dynamic>;
    final rawModules = json['modules'] as List<dynamic>;
    return CourseDetail(
      id: base.id,
      slug: base.slug,
      title: base.title,
      subtitle: base.subtitle,
      description: base.description,
      level: base.level,
      category: base.category,
      instructorId: base.instructorId,
      instructorName: base.instructorName,
      priceCents: base.priceCents,
      currency: base.currency,
      durationHours: base.durationHours,
      coverAccent: base.coverAccent,
      published: base.published,
      lessonsCount: base.lessonsCount,
      nextEdition: base.nextEdition,
      editions: rawEditions
          .map((item) => Edition.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      modules: rawModules
          .map((item) => CourseModule.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final List<Edition> editions;
  final List<CourseModule> modules;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        ...super.toJson(),
        'editions': editions.map((e) => e.toJson()).toList(growable: false),
        'modules': modules.map((m) => m.toJson()).toList(growable: false),
      };
}

/// Paginated/counted course list aligned with OpenAPI `CourseListResponse`.
class CourseListResponse {
  const CourseListResponse({required this.items, required this.total});

  factory CourseListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return CourseListResponse(
      items: rawItems
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      total: json['total'] as int,
    );
  }

  final List<Course> items;
  final int total;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((c) => c.toJson()).toList(growable: false),
        'total': total,
      };
}
