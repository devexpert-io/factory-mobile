import 'package:factory_mobile/core/api/api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Golden OpenAPI 3.0.3 Contract Tests', () {
    test('User and AuthResponse match snake_case schema and round-trip', () {
      final payload = <String, dynamic>{
        'access_token': 'eyJhbGciOiJIUzI1NiJ9.payload.sig',
        'refresh_token': 'rt_a9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': <String, dynamic>{
          'id': 'usr_student_sofia',
          'email': 'sofia.nunez@example.com',
          'full_name': 'Sofía Núñez Álvarez',
          'role': 'student',
          'avatar_initials': 'SN',
          'created_at': '2027-01-10T09:00:00.000Z',
        },
      };

      final auth = AuthResponse.fromJson(payload);
      expect(auth.tokenType, 'Bearer');
      expect(auth.expiresIn, 3600);
      expect(auth.user.fullName, 'Sofía Núñez Álvarez');
      expect(auth.user.role, UserRole.student);
      expect(auth.toJson(), equals(payload));
    });

    test('CourseDetail, Edition, CourseModule, and Lesson preserve int cents and nullability', () {
      final payload = <String, dynamic>{
        'id': 'crs_go_backend',
        'slug': 'arquitectura-apis-go',
        'title': 'Arquitectura de APIs en Go en Producción',
        'subtitle': 'Servicios HTTP mantenibles, SQLite/SQL y dominio puro',
        'description': 'Curso práctico de backend en Go.',
        'level': 'intermediate',
        'category': 'Backend',
        'instructor_id': 'usr_instructor_nino',
        'instructor_name': 'Nino Ruano Martín',
        'price_cents': 49900,
        'currency': 'EUR',
        'duration_hours': 32,
        'cover_accent': '#2563EB',
        'published': true,
        'lessons_count': 9,
        'next_edition': <String, dynamic>{
          'id': 'ed_go_2027_q1',
          'course_id': 'crs_go_backend',
          'code': 'GO-2027-01',
          'name': 'Edición Primavera 2027',
          'start_date': '2027-02-15',
          'end_date': '2027-04-15',
          'capacity': 40,
          'enrolled_count': 1,
          'status': 'active',
        },
        'editions': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'ed_go_2027_q1',
            'course_id': 'crs_go_backend',
            'code': 'GO-2027-01',
            'name': 'Edición Primavera 2027',
            'start_date': '2027-02-15',
            'end_date': '2027-04-15',
            'capacity': 40,
            'enrolled_count': 1,
            'status': 'active',
          },
        ],
        'modules': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'mod_go_1',
            'course_id': 'crs_go_backend',
            'title': 'Fundamentos de arquitectura y límites HTTP',
            'description': 'Routing moderno y separación de dominio.',
            'order_index': 1,
            'lessons': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'les_go_1_1',
                'module_id': 'mod_go_1',
                'title': 'Diseño de servicios HTTP idiomáticos con net/http',
                'duration_minutes': 25,
                'order_index': 1,
                'is_preview': true,
                'content_markdown': '# Bienvenida\n\nContenido de vista previa.',
              },
              <String, dynamic>{
                'id': 'les_go_1_2',
                'module_id': 'mod_go_1',
                'title': 'Middlewares y observabilidad JSONL',
                'duration_minutes': 30,
                'order_index': 2,
                'is_preview': false,
                'content_markdown': null,
              },
            ],
          },
        ],
      };

      final detail = CourseDetail.fromJson(payload);
      expect(detail.priceCents, 49900);
      expect(detail.priceCents, isA<int>());
      expect(detail.nextEdition?.availableSeats, 39);
      expect(detail.modules.single.lessons[0].contentMarkdown, isNotNull);
      expect(detail.modules.single.lessons[1].contentMarkdown, isNull);
      expect(detail.toJson(), equals(payload));
    });

    test('Course rejects floating-point price_cents to enforce int invariant', () {
      final invalidPayload = <String, dynamic>{
        'id': 'crs_bad',
        'slug': 'bad-price',
        'title': 'Bad Price Course',
        'subtitle': 'Subtitle',
        'description': 'Desc',
        'level': 'beginner',
        'category': 'Backend',
        'instructor_id': 'usr_instructor_nino',
        'instructor_name': 'Nino',
        'price_cents': 499.00,
        'currency': 'EUR',
        'duration_hours': 10,
        'cover_accent': '#2563EB',
        'published': true,
        'lessons_count': 3,
      };

      expect(() => Course.fromJson(invalidPayload), throwsFormatException);
    });

    test('EnrollmentDetail and LessonProgressResponse match OpenAPI schema', () {
      final enrollmentPayload = <String, dynamic>{
        'id': 'enr_004',
        'user_id': 'usr_student_sofia',
        'student_name': 'Sofía Núñez Álvarez',
        'course_id': 'crs_sql_perf',
        'course_slug': 'sql-modelado-datos-moderno',
        'course_title': 'SQL Avanzado y Modelado de Datos Moderno',
        'course_accent': '#059669',
        'edition_id': 'ed_sql_2026_q4',
        'edition_name': 'Edición Invierno 2026',
        'order_id': 'ord_004',
        'status': 'completed',
        'progress_percent': 100,
        'completed_lessons': 9,
        'total_lessons': 9,
        'certificate_available': true,
        'enrolled_at': '2026-10-01T10:00:00.000Z',
        'completed_at': '2026-11-28T18:30:00.000Z',
        'revoked_at': null,
        'modules': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'mod_sql_1',
            'title': 'Modelado relacional',
            'description': 'Índices y restricciones.',
            'order_index': 1,
            'lessons': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'les_sql_1_1',
                'module_id': 'mod_sql_1',
                'title': 'Claves foráneas y normalización',
                'content_markdown': '## Índices\n\nUsa `PRAGMA foreign_keys = ON`.',
                'duration_minutes': 20,
                'order_index': 1,
                'completed': true,
                'completed_at': '2026-10-02T12:00:00.000Z',
              },
            ],
          },
        ],
      };

      final detail = EnrollmentDetail.fromJson(enrollmentPayload);
      expect(detail.studentName, 'Sofía Núñez Álvarez');
      expect(detail.certificateAvailable, isTrue);
      expect(detail.revokedAt, isNull);
      expect(detail.toJson(), equals(enrollmentPayload));

      final progressPayload = <String, dynamic>{
        'enrollment_id': 'enr_001',
        'lesson_id': 'les_go_3_3',
        'completed': true,
        'completed_at': '2027-03-01T17:15:00.000Z',
        'progress_percent': 100,
        'completed_lessons': 9,
        'total_lessons': 9,
        'enrollment_status': 'completed',
        'certificate_available': true,
      };
      final progress = LessonProgressResponse.fromJson(progressPayload);
      expect(progress.enrollmentStatus, EnrollmentStatus.completed);
      expect(progress.toJson(), equals(progressPayload));
    });

    test('OrderDetail and PaymentInstallment enforce int cents and exact snake_case keys', () {
      final orderPayload = <String, dynamic>{
        'id': 'ord_002',
        'order_number': 'FC-ORD-2027-0002',
        'user_id': 'usr_student_ana',
        'buyer_name': 'Ana García López',
        'buyer_email': 'ana.test@example.com',
        'course_id': 'crs_testing_ci',
        'course_title': 'Testing Determinista y Calidad en CI/CD',
        'edition_id': 'ed_testing_2027_q1',
        'edition_name': 'Edición Febrero 2027',
        'coupon_code': 'CAMPUS20',
        'payment_plan': 'installments_3',
        'subtotal_cents': 59900,
        'discount_cents': 11980,
        'surcharge_cents': 2396,
        'total_cents': 50316,
        'paid_cents': 33544,
        'refunded_cents': 0,
        'refundable_cents': 33544,
        'currency': 'EUR',
        'status': 'partially_paid',
        'invoice_number': 'FC-2027-000002',
        'can_full_refund': true,
        'refund_reason': null,
        'refunded_at': null,
        'created_at': '2027-02-01T10:00:00.000Z',
        'enrollment_id': 'enr_002',
        'installments': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'inst_002_1',
            'order_id': 'ord_002',
            'installment_number': 1,
            'amount_cents': 16772,
            'due_date': '2027-02-01',
            'status': 'paid',
            'paid_at': '2027-02-01T10:00:05.000Z',
            'payment_reference': 'pay_sim_002_1',
          },
          <String, dynamic>{
            'id': 'inst_002_3',
            'order_id': 'ord_002',
            'installment_number': 3,
            'amount_cents': 16772,
            'due_date': '2027-04-02',
            'status': 'scheduled',
            'paid_at': null,
            'payment_reference': null,
          },
        ],
      };

      final order = OrderDetail.fromJson(orderPayload);
      expect(order.subtotalCents, isA<int>());
      expect(order.totalCents, 50316);
      expect(order.paidCents, 33544);
      expect(order.remainingCents, 16772);
      expect(order.installments.length, 2);
      expect(order.installments[1].status, InstallmentStatus.scheduled);
      expect(order.installments[1].paidAt, isNull);
      expect(order.toJson(), equals(orderPayload));

      // Verify float rejection on Order and PaymentInstallment.
      final floatOrder = Map<String, dynamic>.from(orderPayload)
        ..['total_cents'] = 503.16;
      expect(() => OrderDetail.fromJson(floatOrder), throwsFormatException);

      final floatInstallment = Map<String, dynamic>.from(
        (orderPayload['installments'] as List<Map<String, dynamic>>).first,
      )..['amount_cents'] = 167.72;
      expect(
        () => PaymentInstallment.fromJson(floatInstallment),
        throwsFormatException,
      );
    });

    test('CouponValidationResponse deserializes installment_amounts_cents as strict ints', () {
      final payload = <String, dynamic>{
        'valid': true,
        'coupon_code': 'CAMPUS20',
        'reason': null,
        'subtotal_cents': 59900,
        'discount_cents': 11980,
        'surcharge_cents': 2396,
        'total_cents': 50316,
        'currency': 'EUR',
        'installment_amounts_cents': <int>[16772, 16772, 16772],
      };

      final response = CouponValidationResponse.fromJson(payload);
      expect(response.valid, isTrue);
      expect(response.installmentAmountsCents, <int>[16772, 16772, 16772]);
      expect(response.toJson(), equals(payload));
    });

    test('LegacyInvoice parses both structured JSON and plain-text invoice receipt', () {
      const samplePlainText = '''
============================================================
FACTORY CAMPUS S.L. (ENTORNO DEMO) · FACTURA SIMPLIFICADA
============================================================
Numero:    FC-2027-000001
Pedido:    FC-ORD-2027-0001
Cliente:   Ana García López <ana.test@example.com>
Base imp.: 412,40 EUR
IVA (21%): 86,60 EUR
TOTAL:     499,00 EUR
============================================================
''';

      final parsed = LegacyInvoice.fromPlainText(
        rawText: samplePlainText,
        orderId: 'ord_001',
      );
      expect(parsed.invoiceNumber, 'FC-2027-000001');
      expect(parsed.subtotalBaseCents, 41240);
      expect(parsed.vatCents, 8660);
      expect(parsed.totalCents, 49900);
      expect(parsed.vatRatePercent, 21);

      final jsonPayload = parsed.toJson();
      final roundTrip = LegacyInvoice.fromJson(jsonPayload);
      expect(roundTrip.invoiceNumber, 'FC-2027-000001');
      expect(roundTrip.subtotalBaseCents, 41240);
      expect(roundTrip.vatCents, 8660);
      expect(roundTrip.totalCents, 49900);
    });

    test('SupportTicketDetail and SupportMessage match OpenAPI schema', () {
      final payload = <String, dynamic>{
        'id': 'tkt_001',
        'ticket_number': 'FC-TKT-0001',
        'user_id': 'usr_student_ana',
        'author_name': 'Ana García López',
        'course_id': 'crs_go_backend',
        'order_id': 'ord_001',
        'subject': 'Duda sobre pool de conexiones SQLite en tests paralelos',
        'category': 'technical',
        'status': 'in_progress',
        'priority': 'normal',
        'messages_count': 2,
        'created_at': '2027-02-18T09:30:00.000Z',
        'updated_at': '2027-02-18T11:00:00.000Z',
        'messages': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'msg_001_1',
            'ticket_id': 'tkt_001',
            'author_id': 'usr_student_ana',
            'author_name': 'Ana García López',
            'author_role': 'student',
            'body': '¿Cómo evitáis SQLITE_BUSY en tests paralelos?',
            'is_staff': false,
            'created_at': '2027-02-18T09:30:00.000Z',
          },
          <String, dynamic>{
            'id': 'msg_001_2',
            'ticket_id': 'tkt_001',
            'author_id': 'usr_instructor_nino',
            'author_name': 'Nino Ruano Martín',
            'author_role': 'instructor',
            'body': 'Activando WAL y busy_timeout=5000 en SQLite.',
            'is_staff': true,
            'created_at': '2027-02-18T11:00:00.000Z',
          },
        ],
      };

      final detail = SupportTicketDetail.fromJson(payload);
      expect(detail.ticketNumber, 'FC-TKT-0001');
      expect(detail.messages.length, 2);
      expect(detail.messages[1].isStaff, isTrue);
      expect(detail.messages[1].authorRole, UserRole.instructor);
      expect(detail.toJson(), equals(payload));
    });

    test('ApiException parses OpenAPI ErrorResponse envelope with details', () {
      const errorBody = '''
{
  "error": {
    "code": "payment_declined",
    "message": "El pago ha sido rechazado por la pasarela simulada (tok_decline).",
    "details": {
      "order_id": "ord_failed_01",
      "gateway_code": "card_declined"
    }
  }
}
''';

      final ex = ApiException.fromHttpResponse(
        statusCode: 402,
        body: errorBody,
      );
      expect(ex.statusCode, 402);
      expect(ex.isPaymentRequired, isTrue);
      expect(ex.code, 'payment_declined');
      expect(ex.message, contains('tok_decline'));
      expect(ex.details?['order_id'], 'ord_failed_01');
    });
  });
}
