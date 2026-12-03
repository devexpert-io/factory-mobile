import 'dart:convert';

import 'package:factory_mobile/core/api/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('FactoryApiClient', () {
    test('attaches Bearer token and rotates transparently on 401', () async {
      var meAttempts = 0;
      var refreshCalls = 0;
      AuthResponse? updatedAuth;

      final mockHttp = MockClient((http.Request request) async {
        if (request.url.path == '/api/v1/auth/me') {
          meAttempts++;
          final authHeader = request.headers['Authorization'];
          if (authHeader == 'Bearer expired_jwt') {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'error': <String, dynamic>{
                  'code': 'unauthorized',
                  'message': 'Token expirado.',
                },
              }),
              401,
              headers: <String, String>{
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }
          expect(authHeader, 'Bearer fresh_jwt');
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'id': 'usr_student_ana',
                'email': 'ana.test@example.com',
                'full_name': 'Ana García López',
                'role': 'student',
                'avatar_initials': 'AG',
                'created_at': '2027-01-10T09:00:00Z',
              }),
            ),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        if (request.url.path == '/api/v1/auth/refresh') {
          refreshCalls++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['refresh_token'], 'rt_old_refresh_token_001');
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'access_token': 'fresh_jwt',
                'refresh_token': 'rt_new_refresh_token_002',
                'token_type': 'Bearer',
                'expires_in': 3600,
                'user': <String, dynamic>{
                  'id': 'usr_student_ana',
                  'email': 'ana.test@example.com',
                  'full_name': 'Ana García López',
                  'role': 'student',
                  'avatar_initials': 'AG',
                  'created_at': '2027-01-10T09:00:00Z',
                },
              }),
            ),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        return http.Response('Not Found', 404);
      });

      final client = FactoryApiClient(
        baseUrl: 'http://localhost:8080',
        httpClient: mockHttp,
        onTokensUpdated: (auth) => updatedAuth = auth,
      );
      client.setTokens(
        const AuthTokens(
          accessToken: 'expired_jwt',
          refreshToken: 'rt_old_refresh_token_001',
        ),
      );

      final user = await client.getCurrentUser();
      expect(user.fullName, 'Ana García López');
      expect(meAttempts, 2);
      expect(refreshCalls, 1);
      expect(client.tokens?.accessToken, 'fresh_jwt');
      expect(client.tokens?.refreshToken, 'rt_new_refresh_token_002');
      expect(updatedAuth?.refreshToken, 'rt_new_refresh_token_002');
    });

    test('invokes onSessionExpired and clears tokens when refresh fails', () async {
      var sessionExpiredCalled = false;

      final mockHttp = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{
              'code': 'unauthorized',
              'message': 'Sesión revocada.',
            },
          }),
          401,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      });

      final client = FactoryApiClient(
        baseUrl: 'http://localhost:8080',
        httpClient: mockHttp,
        onSessionExpired: () => sessionExpiredCalled = true,
      );
      client.setTokens(
        const AuthTokens(
          accessToken: 'expired_jwt',
          refreshToken: 'rt_revoked_token_1234',
        ),
      );

      await expectLater(
        () => client.getCurrentUser(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.code, 'code', 'unauthorized'),
        ),
      );
      expect(sessionExpiredCalled, isTrue);
      expect(client.tokens, isNull);
    });

    test('decodes UTF-8 Spanish certificate text cleanly', () async {
      const certText =
          'FACTORY CAMPUS · CERTIFICADO DE FINALIZACIÓN\nAlumna: Sofía Núñez Álvarez\n';
      final mockHttp = MockClient((http.Request request) async {
        expect(
          request.url.path,
          '/api/v1/enrollments/enr_004/certificate',
        );
        expect(request.url.queryParameters['format'], 'text');
        return http.Response.bytes(
          utf8.encode(certText),
          200,
          headers: <String, String>{'content-type': 'text/plain; charset=utf-8'},
        );
      });

      final client = FactoryApiClient(
        baseUrl: 'http://localhost:8080',
        httpClient: mockHttp,
      );
      client.setTokens(
        const AuthTokens(
          accessToken: 'jwt_sofia',
          refreshToken: 'rt_sofia_000000001',
        ),
      );

      final result = await client.downloadCertificate('enr_004', format: 'text');
      expect(result, contains('Sofía Núñez Álvarez'));
      expect(result, contains('FINALIZACIÓN'));
    });

    test('surfaces structured ApiException on 402 payment_declined checkout', () async {
      final mockHttp = MockClient((http.Request request) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, dynamic>{
              'error': <String, dynamic>{
                'code': 'payment_declined',
                'message': 'El pago ha sido rechazado (tok_decline).',
                'details': <String, dynamic>{'order_id': 'ord_failed_01'},
              },
            }),
          ),
          402,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      });

      final client = FactoryApiClient(
        baseUrl: 'http://localhost:8080',
        httpClient: mockHttp,
      );
      client.setTokens(
        const AuthTokens(
          accessToken: 'jwt_ana',
          refreshToken: 'rt_ana_00000000001',
        ),
      );

      await expectLater(
        () => client.checkoutOrder(
          courseId: 'crs_react_ts',
          editionId: 'ed_react_2027_q1',
          paymentPlan: PaymentPlan.single,
          paymentToken: 'tok_decline',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 402)
              .having((e) => e.code, 'code', 'payment_declined')
              .having((e) => e.details?['order_id'], 'order_id', 'ord_failed_01'),
        ),
      );
    });
  });
}
