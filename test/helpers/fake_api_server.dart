import 'dart:convert';

import 'package:factory_mobile/core/api/api.dart';
import 'package:factory_mobile/core/money/money.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Deterministic in-memory mock backend matching `factory-campus-openapi.yaml`
/// and the canonical Día 0 seed dataset for headless widget testing.
class FakeCampusServer {
  FakeCampusServer() {
    _resetState();
  }

  late Map<String, Map<String, dynamic>> _enrollments;
  late Map<String, Map<String, dynamic>> _orders;
  late Map<String, Map<String, dynamic>> _tickets;
  final List<http.Request> recordedRequests = <http.Request>[];

  static final User anaUser = User(
    id: 'usr_student_ana',
    email: 'ana.test@example.com',
    fullName: 'Ana García López',
    role: UserRole.student,
    avatarInitials: 'AG',
    createdAt: DateTime.parse('2027-01-10T09:00:00Z'),
  );

  static final User sofiaUser = User(
    id: 'usr_student_sofia',
    email: 'sofia.nunez@example.com',
    fullName: 'Sofía Núñez Álvarez',
    role: UserRole.student,
    avatarInitials: 'SN',
    createdAt: DateTime.parse('2026-09-20T10:00:00Z'),
  );

  static final User adminUser = User(
    id: 'usr_admin_campus',
    email: 'admin@factory-campus.example',
    fullName: 'Elena Vidal Ruiz',
    role: UserRole.admin,
    avatarInitials: 'EV',
    createdAt: DateTime.parse('2026-09-01T08:00:00Z'),
  );

  static final List<Map<String, dynamic>> _courses = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'crs_go_backend',
      'slug': 'arquitectura-apis-go',
      'title': 'Arquitectura de APIs en Go en Producción',
      'subtitle': 'Servicios HTTP mantenibles, SQLite/SQL y dominio puro',
      'description': 'Diseña servicios Go listos para producción sin sobreingeniería.',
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
          'description': 'Routing moderno, middlewares y dominio puro.',
          'order_index': 1,
          'lessons': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'les_go_1_1',
              'module_id': 'mod_go_1',
              'title': 'Diseño de servicios HTTP idiomáticos con net/http',
              'duration_minutes': 25,
              'order_index': 1,
              'is_preview': true,
              'content_markdown':
                  '# Servicios HTTP en Go\n\nUsa `http.NewServeMux()` y separa el dominio.',
            },
          ],
        },
      ],
    },
    <String, dynamic>{
      'id': 'crs_react_ts',
      'slug': 'react-typescript-escala',
      'title': 'React 19 y TypeScript a Escala',
      'subtitle': 'Contratos OpenAPI tipados, Vitest y arquitectura modular',
      'description': 'Construye aplicaciones React mantenibles con tipado estricto.',
      'level': 'intermediate',
      'category': 'Frontend',
      'instructor_id': 'usr_instructor_carlos',
      'instructor_name': 'Carlos Vega Prieto',
      'price_cents': 44900,
      'currency': 'EUR',
      'duration_hours': 28,
      'cover_accent': '#0D9488',
      'published': true,
      'lessons_count': 9,
      'next_edition': <String, dynamic>{
        'id': 'ed_react_2027_q1',
        'course_id': 'crs_react_ts',
        'code': 'REACT-2027-01',
        'name': 'Edición Marzo 2027',
        'start_date': '2027-03-01',
        'end_date': '2027-05-01',
        'capacity': 35,
        'enrolled_count': 0,
        'status': 'active',
      },
      'editions': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'ed_react_2027_q1',
          'course_id': 'crs_react_ts',
          'code': 'REACT-2027-01',
          'name': 'Edición Marzo 2027',
          'start_date': '2027-03-01',
          'end_date': '2027-05-01',
          'capacity': 35,
          'enrolled_count': 0,
          'status': 'active',
        },
      ],
      'modules': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'mod_react_1',
          'course_id': 'crs_react_ts',
          'title': 'Tipado estricto y contratos API',
          'description': 'Generación de tipos desde OpenAPI.',
          'order_index': 1,
          'lessons': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'les_react_1_1',
              'module_id': 'mod_react_1',
              'title': 'De OpenAPI 3.0 a clientes seguros',
              'duration_minutes': 20,
              'order_index': 1,
              'is_preview': true,
              'content_markdown': '## OpenAPI\n\nGenera tipos sin duplicación.',
            },
          ],
        },
      ],
    },
    <String, dynamic>{
      'id': 'crs_testing_ci',
      'slug': 'testing-calidad-determinista',
      'title': 'Testing Determinista y Calidad en CI/CD',
      'subtitle': 'Suites fiables, contratos y automatización en CI',
      'description': 'Domina testing determinista para backends y apps.',
      'level': 'advanced',
      'category': 'Calidad',
      'instructor_id': 'usr_instructor_nino',
      'instructor_name': 'Nino Ruano Martín',
      'price_cents': 59900,
      'currency': 'EUR',
      'duration_hours': 40,
      'cover_accent': '#D97706',
      'published': true,
      'lessons_count': 9,
      'next_edition': <String, dynamic>{
        'id': 'ed_testing_2027_q1',
        'course_id': 'crs_testing_ci',
        'code': 'TEST-2027-01',
        'name': 'Edición Febrero 2027',
        'start_date': '2027-02-22',
        'end_date': '2027-04-22',
        'capacity': 25,
        'enrolled_count': 1,
        'status': 'active',
      },
      'editions': <Map<String, dynamic>>[],
      'modules': <Map<String, dynamic>>[],
    },
  ];

  void _resetState() {
    _enrollments = <String, Map<String, dynamic>>{
      'enr_001': <String, dynamic>{
        'id': 'enr_001',
        'user_id': 'usr_student_ana',
        'student_name': 'Ana García López',
        'course_id': 'crs_go_backend',
        'course_slug': 'arquitectura-apis-go',
        'course_title': 'Arquitectura de APIs en Go en Producción',
        'course_accent': '#2563EB',
        'edition_id': 'ed_go_2027_q1',
        'edition_name': 'Edición Primavera 2027',
        'order_id': 'ord_001',
        'status': 'active',
        'progress_percent': 50,
        'completed_lessons': 1,
        'total_lessons': 2,
        'certificate_available': false,
        'enrolled_at': '2027-02-10T10:00:00Z',
        'completed_at': null,
        'revoked_at': null,
        'modules': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'mod_go_1',
            'title': 'Fundamentos de arquitectura',
            'description': 'Separación HTTP y dominio.',
            'order_index': 1,
            'lessons': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'les_go_1_1',
                'module_id': 'mod_go_1',
                'title': 'Servicios HTTP con net/http',
                'content_markdown':
                    '# Servicios HTTP\n\nSeparación limpia de **handlers** y `billing`.',
                'duration_minutes': 25,
                'order_index': 1,
                'completed': true,
                'completed_at': '2027-02-11T10:00:00Z',
              },
              <String, dynamic>{
                'id': 'les_go_1_2',
                'module_id': 'mod_go_1',
                'title': 'Transacciones SQLite en modo WAL',
                'content_markdown':
                    '## SQLite WAL\n\nActiva `PRAGMA journal_mode = WAL`.\n\n```sql\nPRAGMA foreign_keys = ON;\n```',
                'duration_minutes': 30,
                'order_index': 2,
                'completed': false,
                'completed_at': null,
              },
            ],
          },
        ],
      },
      'enr_004': <String, dynamic>{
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
        'completed_lessons': 1,
        'total_lessons': 1,
        'certificate_available': true,
        'enrolled_at': '2026-10-01T09:00:00Z',
        'completed_at': '2026-11-28T18:30:00Z',
        'revoked_at': null,
        'modules': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'mod_sql_1',
            'title': 'Modelado moderno',
            'description': 'Índices compuestos y planes de ejecución.',
            'order_index': 1,
            'lessons': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'les_sql_1_1',
                'module_id': 'mod_sql_1',
                'title': 'Análisis de EXPLAIN QUERY PLAN',
                'content_markdown': '# EXPLAIN\n\nVerifica los índices de cada consulta.',
                'duration_minutes': 20,
                'order_index': 1,
                'completed': true,
                'completed_at': '2026-11-28T18:30:00Z',
              },
            ],
          },
        ],
      },
    };

    _orders = <String, Map<String, dynamic>>{
      'ord_002': <String, dynamic>{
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
        'created_at': '2027-02-01T10:00:00Z',
        'enrollment_id': 'enr_002',
        'installments': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'inst_002_1',
            'order_id': 'ord_002',
            'installment_number': 1,
            'amount_cents': 16772,
            'due_date': '2027-02-01',
            'status': 'paid',
            'paid_at': '2027-02-01T10:00:05Z',
            'payment_reference': 'pay_sim_002_1',
          },
          <String, dynamic>{
            'id': 'inst_002_2',
            'order_id': 'ord_002',
            'installment_number': 2,
            'amount_cents': 16772,
            'due_date': '2027-03-03',
            'status': 'paid',
            'paid_at': '2027-03-03T10:00:05Z',
            'payment_reference': 'pay_sim_002_2',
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
      },
      'ord_003': <String, dynamic>{
        'id': 'ord_003',
        'order_number': 'FC-ORD-2027-0003',
        'user_id': 'usr_student_ana',
        'buyer_name': 'Ana García López',
        'buyer_email': 'ana.test@example.com',
        'course_id': 'crs_flutter_pro',
        'course_title': 'Flutter Multiplataforma de 0 a Producción',
        'edition_id': 'ed_flutter_2027_q1',
        'edition_name': 'Edición Marzo 2027',
        'coupon_code': 'BIENVENIDA50',
        'payment_plan': 'single',
        'subtotal_cents': 49900,
        'discount_cents': 5000,
        'surcharge_cents': 0,
        'total_cents': 44900,
        'paid_cents': 44900,
        'refunded_cents': 44900,
        'refundable_cents': 0,
        'currency': 'EUR',
        'status': 'refunded',
        'invoice_number': 'FC-2027-000003',
        'can_full_refund': false,
        'refund_reason': 'Desistimiento dentro de los 14 días',
        'refunded_at': '2027-02-15T12:00:00Z',
        'created_at': '2027-02-12T10:00:00Z',
        'enrollment_id': 'enr_003',
        'installments': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'inst_003_1',
            'order_id': 'ord_003',
            'installment_number': 1,
            'amount_cents': 44900,
            'due_date': '2027-02-12',
            'status': 'refunded',
            'paid_at': '2027-02-12T10:00:05Z',
            'payment_reference': 'pay_sim_003_1',
          },
        ],
      },
    };

    _tickets = <String, Map<String, dynamic>>{
      'tkt_001': <String, dynamic>{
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
        'created_at': '2027-02-18T09:30:00Z',
        'updated_at': '2027-02-18T11:00:00Z',
        'messages': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'msg_001_1',
            'ticket_id': 'tkt_001',
            'author_id': 'usr_student_ana',
            'author_name': 'Ana García López',
            'author_role': 'student',
            'body': '¿Qué PRAGMA recomendáis para evitar bloqueos en SQLite?',
            'is_staff': false,
            'created_at': '2027-02-18T09:30:00Z',
          },
          <String, dynamic>{
            'id': 'msg_001_2',
            'ticket_id': 'tkt_001',
            'author_id': 'usr_instructor_nino',
            'author_name': 'Nino Ruano Martín',
            'author_role': 'instructor',
            'body': 'Usa WAL y busy_timeout=5000 en la apertura de la conexión.',
            'is_staff': true,
            'created_at': '2027-02-18T11:00:00Z',
          },
        ],
      },
    };
  }

  FactoryApiClient createApiClient({AuthTokens? initialTokens}) {
    final client = FactoryApiClient(
      baseUrl: 'http://localhost:8080',
      httpClient: MockClient(_handle),
    );
    if (initialTokens != null) {
      client.setTokens(initialTokens);
    }
    return client;
  }

  Future<http.Response> _handle(http.Request req) async {
    recordedRequests.add(req);
    final path = req.url.path;
    final method = req.method;

    // Auth endpoints
    if (method == 'POST' && path == '/api/v1/auth/login') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final email = (body['email'] as String).toLowerCase();
      final password = body['password'] as String;
      if (password != 'DemoCampus2027!') {
        return _jsonResponse(401, <String, dynamic>{
          'error': <String, dynamic>{
            'code': 'unauthorized',
            'message': 'Credenciales inválidas.',
          },
        });
      }
      final user = email == sofiaUser.email
          ? sofiaUser
          : email == adminUser.email
              ? adminUser
              : anaUser;
      return _jsonResponse(200, <String, dynamic>{
        'access_token': 'jwt_${user.id}',
        'refresh_token': 'rt_${user.id}_000000001',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': user.toJson(),
      });
    }

    if (method == 'POST' && path == '/api/v1/auth/register') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final user = User(
        id: 'usr_new_student',
        email: body['email'] as String,
        fullName: body['full_name'] as String,
        role: UserRole.student,
        avatarInitials: 'LM',
        createdAt: DateTime.parse('2027-03-01T10:00:00Z'),
      );
      return _jsonResponse(201, <String, dynamic>{
        'access_token': 'jwt_new_student',
        'refresh_token': 'rt_new_student_00001',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': user.toJson(),
      });
    }

    if (method == 'POST' && path == '/api/v1/auth/logout') {
      return http.Response('', 204);
    }

    // Catalog endpoints
    if (method == 'GET' && path == '/api/v1/courses') {
      final q = req.url.queryParameters['q']?.toLowerCase() ?? '';
      final category = req.url.queryParameters['category'];
      final level = req.url.queryParameters['level'];

      final filtered = _courses.where((c) {
        if (q.isNotEmpty) {
          final hay =
              '${c['title']} ${c['subtitle']} ${c['description']}'.toLowerCase();
          if (!hay.contains(q)) {
            return false;
          }
        }
        if (category != null && c['category'] != category) {
          return false;
        }
        if (level != null && c['level'] != level) {
          return false;
        }
        return true;
      }).toList();

      return _jsonResponse(200, <String, dynamic>{
        'items': filtered,
        'total': filtered.length,
      });
    }

    if (method == 'GET' && path.startsWith('/api/v1/courses/')) {
      final courseId = path.split('/').last;
      final course = _courses.firstWhere(
        (c) => c['id'] == courseId || c['slug'] == courseId,
        orElse: () => <String, dynamic>{},
      );
      if (course.isEmpty) {
        return _jsonResponse(404, _error('not_found', 'Curso no encontrado.'));
      }
      return _jsonResponse(200, course);
    }

    // Coupons & checkout
    if (method == 'POST' && path == '/api/v1/coupons/validate') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final courseId = body['course_id'] as String;
      final plan = PaymentPlan.fromApi(body['payment_plan'] as String);
      final code = (body['coupon_code'] as String?)?.toUpperCase();
      final course = _courses.firstWhere((c) => c['id'] == courseId);
      final subtotal = course['price_cents'] as int;

      if (code == 'CAMPUS20') {
        final pricing = computePricingBreakdown(
          subtotalCents: subtotal,
          paymentPlan: plan,
          discountType: DiscountType.percentage,
          discountValue: 20,
        );
        return _jsonResponse(200, <String, dynamic>{
          'valid': true,
          'coupon_code': 'CAMPUS20',
          'reason': null,
          'subtotal_cents': pricing.subtotalCents,
          'discount_cents': pricing.discountCents,
          'surcharge_cents': pricing.surchargeCents,
          'total_cents': pricing.totalCents,
          'currency': 'EUR',
          'installment_amounts_cents': pricing.installmentAmountsCents,
        });
      }

      final basePricing = computePricingBreakdown(
        subtotalCents: subtotal,
        paymentPlan: plan,
      );
      return _jsonResponse(200, <String, dynamic>{
        'valid': false,
        'coupon_code': code,
        'reason': 'El cupón $code ha caducado o no es válido.',
        'subtotal_cents': basePricing.subtotalCents,
        'discount_cents': 0,
        'surcharge_cents': basePricing.surchargeCents,
        'total_cents': basePricing.totalCents,
        'currency': 'EUR',
        'installment_amounts_cents': basePricing.installmentAmountsCents,
      });
    }

    if (method == 'POST' && path == '/api/v1/orders/checkout') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      if (body['payment_token'] == 'tok_decline') {
        return _jsonResponse(
          402,
          _error(
            'payment_declined',
            'El pago ha sido rechazado por la pasarela simulada (tok_decline).',
          ),
        );
      }
      final courseId = body['course_id'] as String;
      final plan = PaymentPlan.fromApi(body['payment_plan'] as String);
      final code = (body['coupon_code'] as String?)?.toUpperCase();
      final course = _courses.firstWhere((c) => c['id'] == courseId);
      final pricing = computePricingBreakdown(
        subtotalCents: course['price_cents'] as int,
        paymentPlan: plan,
        discountType: code == 'CAMPUS20' ? DiscountType.percentage : null,
        discountValue: code == 'CAMPUS20' ? 20 : null,
      );
      final order = <String, dynamic>{
        'id': 'ord_new_01',
        'order_number': 'FC-ORD-2027-0099',
        'user_id': anaUser.id,
        'buyer_name': anaUser.fullName,
        'buyer_email': anaUser.email,
        'course_id': courseId,
        'course_title': course['title'],
        'edition_id': body['edition_id'],
        'edition_name': 'Edición Marzo 2027',
        'coupon_code': code,
        'payment_plan': plan.apiValue,
        'subtotal_cents': pricing.subtotalCents,
        'discount_cents': pricing.discountCents,
        'surcharge_cents': pricing.surchargeCents,
        'total_cents': pricing.totalCents,
        'paid_cents': pricing.firstInstallmentCents,
        'refunded_cents': 0,
        'refundable_cents': pricing.firstInstallmentCents,
        'currency': 'EUR',
        'status': plan == PaymentPlan.single ? 'paid' : 'partially_paid',
        'invoice_number': 'FC-2027-000099',
        'can_full_refund': true,
        'refund_reason': null,
        'refunded_at': null,
        'created_at': '2027-03-01T12:00:00Z',
        'enrollment_id': 'enr_new_01',
        'installments': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'inst_new_1',
            'order_id': 'ord_new_01',
            'installment_number': 1,
            'amount_cents': pricing.firstInstallmentCents,
            'due_date': '2027-03-01',
            'status': 'paid',
            'paid_at': '2027-03-01T12:00:01Z',
            'payment_reference': 'pay_sim_new_1',
          },
        ],
      };
      final enrollment = <String, dynamic>{
        'id': 'enr_new_01',
        'user_id': anaUser.id,
        'student_name': anaUser.fullName,
        'course_id': courseId,
        'course_slug': course['slug'],
        'course_title': course['title'],
        'course_accent': course['cover_accent'],
        'edition_id': body['edition_id'],
        'edition_name': 'Edición Marzo 2027',
        'order_id': 'ord_new_01',
        'status': 'active',
        'progress_percent': 0,
        'completed_lessons': 0,
        'total_lessons': 9,
        'certificate_available': false,
        'enrolled_at': '2027-03-01T12:00:00Z',
        'completed_at': null,
        'revoked_at': null,
      };
      return _jsonResponse(201, <String, dynamic>{
        'order': order,
        'enrollment': enrollment,
      });
    }

    // Learning endpoints
    if (method == 'GET' && path == '/api/v1/enrollments') {
      final list = _enrollments.values.toList();
      return _jsonResponse(200, <String, dynamic>{
        'items': list,
        'total': list.length,
      });
    }

    final certMatch =
        RegExp(r'^/api/v1/enrollments/([^/]+)/certificate$').firstMatch(path);
    if (method == 'GET' && certMatch != null) {
      final enrId = certMatch.group(1)!;
      final enr = _enrollments[enrId];
      if (enr == null) {
        return _jsonResponse(404, _error('not_found', 'Matrícula no encontrada.'));
      }
      final cert = '''
FACTORY CAMPUS · CERTIFICADO DE FINALIZACIÓN
Código: FC-CERT-$enrId
Alumna: ${enr['student_name']}
Curso:  ${enr['course_title']}
''';
      return http.Response.bytes(
        utf8.encode(cert),
        200,
        headers: <String, String>{'content-type': 'text/plain; charset=utf-8'},
      );
    }

    final progressMatch = RegExp(
      r'^/api/v1/enrollments/([^/]+)/lessons/([^/]+)/progress$',
    ).firstMatch(path);
    if (method == 'PUT' && progressMatch != null) {
      final enrId = progressMatch.group(1)!;
      final lessonId = progressMatch.group(2)!;
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final completed = body['completed'] as bool;
      final enr = _enrollments[enrId]!;
      final modules = enr['modules'] as List<Map<String, dynamic>>;
      var completedCount = 0;
      var totalCount = 0;
      for (final m in modules) {
        for (final l in m['lessons'] as List<Map<String, dynamic>>) {
          totalCount++;
          if (l['id'] == lessonId) {
            l['completed'] = completed;
            l['completed_at'] = completed ? '2027-03-01T15:00:00Z' : null;
          }
          if (l['completed'] == true) {
            completedCount++;
          }
        }
      }
      final pct =
          totalCount == 0 ? 0 : ((completedCount * 100 + totalCount ~/ 2) ~/ totalCount);
      final isDone = completedCount == totalCount && totalCount > 0;
      enr['completed_lessons'] = completedCount;
      enr['progress_percent'] = pct;
      enr['status'] = isDone ? 'completed' : 'active';
      enr['certificate_available'] = isDone;

      return _jsonResponse(200, <String, dynamic>{
        'enrollment_id': enrId,
        'lesson_id': lessonId,
        'completed': completed,
        'completed_at': completed ? '2027-03-01T15:00:00Z' : null,
        'progress_percent': pct,
        'completed_lessons': completedCount,
        'total_lessons': totalCount,
        'enrollment_status': enr['status'],
        'certificate_available': isDone,
      });
    }

    final enrDetailMatch =
        RegExp(r'^/api/v1/enrollments/([^/]+)$').firstMatch(path);
    if (method == 'GET' && enrDetailMatch != null) {
      final enr = _enrollments[enrDetailMatch.group(1)!];
      if (enr == null) {
        return _jsonResponse(404, _error('not_found', 'Matrícula no encontrada.'));
      }
      return _jsonResponse(200, enr);
    }

    // Orders endpoints
    if (method == 'GET' && path == '/api/v1/orders') {
      final list = _orders.values.toList();
      return _jsonResponse(200, <String, dynamic>{
        'items': list,
        'total': list.length,
      });
    }

    final invoiceMatch =
        RegExp(r'^/api/v1/orders/([^/]+)/invoice$').firstMatch(path);
    if (method == 'GET' && invoiceMatch != null) {
      final orderId = invoiceMatch.group(1)!;
      final order = _orders[orderId];
      if (order == null) {
        return _jsonResponse(404, _error('not_found', 'Factura no encontrada.'));
      }
      const rawInvoice = '''
============================================================
FACTORY CAMPUS S.L. (ENTORNO DEMO) · FACTURA SIMPLIFICADA
============================================================
Numero:    FC-2027-000002
Pedido:    FC-ORD-2027-0002
Cliente:   Ana García López <ana.test@example.com>
Base imp.: 415,83 EUR
IVA (21%): 87,33 EUR
TOTAL:     503,16 EUR
============================================================
''';
      return http.Response.bytes(
        utf8.encode(rawInvoice),
        200,
        headers: <String, String>{'content-type': 'text/plain; charset=utf-8'},
      );
    }

    final payInstMatch = RegExp(
      r'^/api/v1/orders/([^/]+)/installments/(\d+)/pay$',
    ).firstMatch(path);
    if (method == 'POST' && payInstMatch != null) {
      final orderId = payInstMatch.group(1)!;
      final instNum = int.parse(payInstMatch.group(2)!);
      final order = _orders[orderId]!;
      final installments = order['installments'] as List<Map<String, dynamic>>;
      for (final inst in installments) {
        if (inst['installment_number'] == instNum) {
          inst['status'] = 'paid';
          inst['paid_at'] = '2027-04-02T09:00:00Z';
          inst['payment_reference'] = 'pay_sim_002_$instNum';
          order['paid_cents'] =
              (order['paid_cents'] as int) + (inst['amount_cents'] as int);
          order['refundable_cents'] = order['paid_cents'];
        }
      }
      if (order['paid_cents'] == order['total_cents']) {
        order['status'] = 'paid';
      }
      return _jsonResponse(200, order);
    }

    final orderDetailMatch =
        RegExp(r'^/api/v1/orders/([^/]+)$').firstMatch(path);
    if (method == 'GET' && orderDetailMatch != null) {
      final order = _orders[orderDetailMatch.group(1)!];
      if (order == null) {
        return _jsonResponse(404, _error('not_found', 'Pedido no encontrado.'));
      }
      return _jsonResponse(200, order);
    }

    // Support endpoints
    if (method == 'GET' && path == '/api/v1/tickets') {
      final list = _tickets.values.toList();
      return _jsonResponse(200, <String, dynamic>{
        'items': list,
        'total': list.length,
      });
    }

    if (method == 'POST' && path == '/api/v1/tickets') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final created = <String, dynamic>{
        'id': 'tkt_new_01',
        'ticket_number': 'FC-TKT-0099',
        'user_id': anaUser.id,
        'author_name': anaUser.fullName,
        'course_id': body['course_id'],
        'order_id': body['order_id'],
        'subject': body['subject'],
        'category': body['category'],
        'status': 'open',
        'priority': body['priority'] ?? 'normal',
        'messages_count': 1,
        'created_at': '2027-03-02T10:00:00Z',
        'updated_at': '2027-03-02T10:00:00Z',
        'messages': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'msg_new_1',
            'ticket_id': 'tkt_new_01',
            'author_id': anaUser.id,
            'author_name': anaUser.fullName,
            'author_role': 'student',
            'body': body['message'],
            'is_staff': false,
            'created_at': '2027-03-02T10:00:00Z',
          },
        ],
      };
      _tickets['tkt_new_01'] = created;
      return _jsonResponse(201, created);
    }

    final ticketMsgMatch =
        RegExp(r'^/api/v1/tickets/([^/]+)/messages$').firstMatch(path);
    if (method == 'POST' && ticketMsgMatch != null) {
      final ticketId = ticketMsgMatch.group(1)!;
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final ticket = _tickets[ticketId]!;
      final msg = <String, dynamic>{
        'id': 'msg_reply_${DateTime.now().microsecondsSinceEpoch}',
        'ticket_id': ticketId,
        'author_id': anaUser.id,
        'author_name': anaUser.fullName,
        'author_role': 'student',
        'body': body['body'],
        'is_staff': false,
        'created_at': '2027-03-02T12:00:00Z',
      };
      (ticket['messages'] as List<Map<String, dynamic>>).add(msg);
      ticket['messages_count'] =
          (ticket['messages'] as List<Map<String, dynamic>>).length;
      return _jsonResponse(201, msg);
    }

    final ticketDetailMatch =
        RegExp(r'^/api/v1/tickets/([^/]+)$').firstMatch(path);
    if (method == 'GET' && ticketDetailMatch != null) {
      final ticket = _tickets[ticketDetailMatch.group(1)!];
      if (ticket == null) {
        return _jsonResponse(404, _error('not_found', 'Ticket no encontrado.'));
      }
      return _jsonResponse(200, ticket);
    }

    return _jsonResponse(404, _error('not_found', 'Ruta no simulada: $path'));
  }

  static http.Response _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      statusCode,
      headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
    );
  }

  static Map<String, dynamic> _error(String code, String message) {
    return <String, dynamic>{
      'error': <String, dynamic>{
        'code': code,
        'message': message,
      },
    };
  }
}
