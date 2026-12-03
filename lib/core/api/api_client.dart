import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';
import 'models/models.dart';

/// Immutable token pair stored in memory and synced with [AuthController].
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
  });

  final String accessToken;
  final String refreshToken;
}

/// Callback fired whenever token rotation produces a new [AuthResponse].
typedef TokensUpdatedCallback = FutureOr<void> Function(AuthResponse response);

/// Callback fired when a 401 cannot be recovered by refresh token rotation.
typedef SessionExpiredCallback = FutureOr<void> Function();

/// Typed HTTP client aligned 100% with `factory-campus-openapi.yaml`.
class FactoryApiClient {
  FactoryApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.onTokensUpdated,
    this.onSessionExpired,
  })  : baseUrl = _normalizeBaseUrl(baseUrl ?? AppConfig.apiBaseUrl),
        _http = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null;

  final String baseUrl;
  final http.Client _http;
  final bool _ownsHttpClient;

  TokensUpdatedCallback? onTokensUpdated;
  SessionExpiredCallback? onSessionExpired;

  AuthTokens? _tokens;
  Future<bool>? _refreshInFlight;

  AuthTokens? get tokens => _tokens;

  void setTokens(AuthTokens? tokens) {
    _tokens = tokens;
  }

  void clearTokens() {
    _tokens = null;
  }

  void close() {
    if (_ownsHttpClient) {
      _http.close();
    }
  }

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  // ---------------------------------------------------------------------------
  // System
  // ---------------------------------------------------------------------------

  Future<HealthResponse> getHealth() async {
    final json = await _requestJson(
      method: 'GET',
      path: '/healthz',
      requiresAuth: false,
    );
    return HealthResponse.fromJson(json);
  }

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/auth/register',
      requiresAuth: false,
      allowRefreshRetry: false,
      body: <String, dynamic>{
        'email': email.trim(),
        'password': password,
        'full_name': fullName.trim(),
      },
    );
    final auth = AuthResponse.fromJson(json);
    setTokens(
      AuthTokens(
        accessToken: auth.accessToken,
        refreshToken: auth.refreshToken,
      ),
    );
    return auth;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/auth/login',
      requiresAuth: false,
      allowRefreshRetry: false,
      body: <String, dynamic>{
        'email': email.trim(),
        'password': password,
      },
    );
    final auth = AuthResponse.fromJson(json);
    setTokens(
      AuthTokens(
        accessToken: auth.accessToken,
        refreshToken: auth.refreshToken,
      ),
    );
    return auth;
  }

  Future<AuthResponse> refreshAuthToken(String refreshToken) async {
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/auth/refresh',
      requiresAuth: false,
      allowRefreshRetry: false,
      body: <String, dynamic>{
        'refresh_token': refreshToken,
      },
    );
    final auth = AuthResponse.fromJson(json);
    setTokens(
      AuthTokens(
        accessToken: auth.accessToken,
        refreshToken: auth.refreshToken,
      ),
    );
    return auth;
  }

  Future<void> logout({String? refreshToken}) async {
    final tokenToRevoke = refreshToken ?? _tokens?.refreshToken;
    if (tokenToRevoke == null || tokenToRevoke.isEmpty) {
      clearTokens();
      return;
    }
    try {
      await _sendRequest(
        method: 'POST',
        path: '/api/v1/auth/logout',
        requiresAuth: true,
        allowRefreshRetry: false,
        body: <String, dynamic>{'refresh_token': tokenToRevoke},
      );
    } finally {
      clearTokens();
    }
  }

  Future<User> getCurrentUser() async {
    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/auth/me',
      requiresAuth: true,
    );
    return User.fromJson(json);
  }

  // ---------------------------------------------------------------------------
  // Catalog
  // ---------------------------------------------------------------------------

  Future<CourseListResponse> listCourses({
    String? query,
    String? category,
    CourseLevel? level,
    bool includeUnpublished = false,
  }) async {
    final queryParams = <String, String>{};
    if (query != null && query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }
    if (category != null && category.trim().isNotEmpty) {
      queryParams['category'] = category.trim();
    }
    if (level != null) {
      queryParams['level'] = level.apiValue;
    }
    if (includeUnpublished) {
      queryParams['include_unpublished'] = 'true';
    }

    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/courses',
      queryParameters: queryParams.isEmpty ? null : queryParams,
      requiresAuth: false,
      sendOptionalBearer: true,
    );
    return CourseListResponse.fromJson(json);
  }

  Future<CourseDetail> getCourseDetail(String courseId) async {
    final encodedId = Uri.encodeComponent(courseId);
    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/courses/$encodedId',
      requiresAuth: false,
      sendOptionalBearer: true,
    );
    return CourseDetail.fromJson(json);
  }

  // ---------------------------------------------------------------------------
  // Learning
  // ---------------------------------------------------------------------------

  Future<EnrollmentListResponse> listEnrollments({
    EnrollmentStatus? status,
    String? courseId,
  }) async {
    final queryParams = <String, String>{};
    if (status != null) {
      queryParams['status'] = status.apiValue;
    }
    if (courseId != null && courseId.isNotEmpty) {
      queryParams['course_id'] = courseId;
    }

    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/enrollments',
      queryParameters: queryParams.isEmpty ? null : queryParams,
      requiresAuth: true,
    );
    return EnrollmentListResponse.fromJson(json);
  }

  Future<EnrollmentDetail> getEnrollmentDetail(String enrollmentId) async {
    final encodedId = Uri.encodeComponent(enrollmentId);
    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/enrollments/$encodedId',
      requiresAuth: true,
    );
    return EnrollmentDetail.fromJson(json);
  }

  Future<LessonProgressResponse> updateLessonProgress({
    required String enrollmentId,
    required String lessonId,
    required bool completed,
  }) async {
    final encEnrollment = Uri.encodeComponent(enrollmentId);
    final encLesson = Uri.encodeComponent(lessonId);
    final json = await _requestJson(
      method: 'PUT',
      path: '/api/v1/enrollments/$encEnrollment/lessons/$encLesson/progress',
      requiresAuth: true,
      body: <String, dynamic>{'completed': completed},
    );
    return LessonProgressResponse.fromJson(json);
  }

  /// Downloads the UTF-8 completion certificate (`format`: `'text'` or `'html'`).
  Future<String> downloadCertificate(
    String enrollmentId, {
    String format = 'text',
  }) async {
    final encEnrollment = Uri.encodeComponent(enrollmentId);
    final response = await _sendRequest(
      method: 'GET',
      path: '/api/v1/enrollments/$encEnrollment/certificate',
      queryParameters: <String, String>{'format': format},
      requiresAuth: true,
      acceptHeader: format == 'html' ? 'text/html' : 'text/plain',
    );
    return utf8.decode(response.bodyBytes);
  }

  // ---------------------------------------------------------------------------
  // Billing & Legacy Invoicing (Día 0: full refund only, NO partial refund)
  // ---------------------------------------------------------------------------

  Future<CouponValidationResponse> validateCoupon({
    required String courseId,
    required PaymentPlan paymentPlan,
    String? couponCode,
  }) async {
    final trimmedCoupon = couponCode?.trim();
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/coupons/validate',
      requiresAuth: true,
      body: <String, dynamic>{
        'course_id': courseId,
        'payment_plan': paymentPlan.apiValue,
        'coupon_code':
            (trimmedCoupon != null && trimmedCoupon.isNotEmpty)
                ? trimmedCoupon.toUpperCase()
                : null,
      },
    );
    return CouponValidationResponse.fromJson(json);
  }

  Future<CheckoutResponse> checkoutOrder({
    required String courseId,
    required String editionId,
    required PaymentPlan paymentPlan,
    String? couponCode,
    String paymentToken = AppConfig.tokenOk,
  }) async {
    final trimmedCoupon = couponCode?.trim();
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/orders/checkout',
      requiresAuth: true,
      body: <String, dynamic>{
        'course_id': courseId,
        'edition_id': editionId,
        'payment_plan': paymentPlan.apiValue,
        'coupon_code':
            (trimmedCoupon != null && trimmedCoupon.isNotEmpty)
                ? trimmedCoupon.toUpperCase()
                : null,
        'payment_token': paymentToken,
      },
    );
    return CheckoutResponse.fromJson(json);
  }

  Future<OrderListResponse> listOrders({
    OrderStatus? status,
    String? userId,
  }) async {
    final queryParams = <String, String>{};
    if (status != null) {
      queryParams['status'] = status.apiValue;
    }
    if (userId != null && userId.isNotEmpty) {
      queryParams['user_id'] = userId;
    }

    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/orders',
      queryParameters: queryParams.isEmpty ? null : queryParams,
      requiresAuth: true,
    );
    return OrderListResponse.fromJson(json);
  }

  Future<OrderDetail> getOrderDetail(String orderId) async {
    final encodedId = Uri.encodeComponent(orderId);
    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/orders/$encodedId',
      requiresAuth: true,
    );
    return OrderDetail.fromJson(json);
  }

  Future<OrderDetail> payInstallment({
    required String orderId,
    required int installmentNumber,
    String paymentToken = AppConfig.tokenOk,
  }) async {
    final encodedId = Uri.encodeComponent(orderId);
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/orders/$encodedId/installments/$installmentNumber/pay',
      requiresAuth: true,
      body: <String, dynamic>{
        'payment_token': paymentToken,
      },
    );
    return OrderDetail.fromJson(json);
  }

  /// Día 0 full refund (admin only). Partial refunds are reserved for M1/M3.
  Future<OrderDetail> fullRefundOrder({
    required String orderId,
    String? reason,
  }) async {
    final encodedId = Uri.encodeComponent(orderId);
    final body = <String, dynamic>{};
    if (reason != null && reason.trim().isNotEmpty) {
      body['reason'] = reason.trim();
    }
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/orders/$encodedId/refund',
      requiresAuth: true,
      body: body,
    );
    return OrderDetail.fromJson(json);
  }

  /// Fetches the plain-text sequential receipt generated by `internal/legacy/invoicing/`.
  Future<LegacyInvoice> getOrderInvoice(
    String orderId, {
    Order? order,
  }) async {
    final encodedId = Uri.encodeComponent(orderId);
    final response = await _sendRequest(
      method: 'GET',
      path: '/api/v1/orders/$encodedId/invoice',
      requiresAuth: true,
      acceptHeader: 'text/plain',
    );
    final rawText = utf8.decode(response.bodyBytes);
    return LegacyInvoice.fromPlainText(
      rawText: rawText,
      orderId: orderId,
      order: order,
    );
  }

  // ---------------------------------------------------------------------------
  // Support
  // ---------------------------------------------------------------------------

  Future<TicketListResponse> listTickets({
    TicketStatus? status,
    TicketCategory? category,
  }) async {
    final queryParams = <String, String>{};
    if (status != null) {
      queryParams['status'] = status.apiValue;
    }
    if (category != null) {
      queryParams['category'] = category.apiValue;
    }

    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/tickets',
      queryParameters: queryParams.isEmpty ? null : queryParams,
      requiresAuth: true,
    );
    return TicketListResponse.fromJson(json);
  }

  Future<SupportTicketDetail> createTicket({
    required String subject,
    required TicketCategory category,
    TicketPriority priority = TicketPriority.normal,
    String? courseId,
    String? orderId,
    required String message,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/tickets',
      requiresAuth: true,
      body: <String, dynamic>{
        'subject': subject.trim(),
        'category': category.apiValue,
        'priority': priority.apiValue,
        'course_id': (courseId != null && courseId.isNotEmpty) ? courseId : null,
        'order_id': (orderId != null && orderId.isNotEmpty) ? orderId : null,
        'message': message.trim(),
      },
    );
    return SupportTicketDetail.fromJson(json);
  }

  Future<SupportTicketDetail> getTicketDetail(String ticketId) async {
    final encodedId = Uri.encodeComponent(ticketId);
    final json = await _requestJson(
      method: 'GET',
      path: '/api/v1/tickets/$encodedId',
      requiresAuth: true,
    );
    return SupportTicketDetail.fromJson(json);
  }

  Future<SupportMessage> createTicketMessage({
    required String ticketId,
    required String body,
  }) async {
    final encodedId = Uri.encodeComponent(ticketId);
    final json = await _requestJson(
      method: 'POST',
      path: '/api/v1/tickets/$encodedId/messages',
      requiresAuth: true,
      body: <String, dynamic>{'body': body.trim()},
    );
    return SupportMessage.fromJson(json);
  }

  Future<SupportTicket> updateTicket({
    required String ticketId,
    TicketStatus? status,
    TicketPriority? priority,
  }) async {
    final encodedId = Uri.encodeComponent(ticketId);
    final body = <String, dynamic>{};
    if (status != null) {
      body['status'] = status.apiValue;
    }
    if (priority != null) {
      body['priority'] = priority.apiValue;
    }
    final json = await _requestJson(
      method: 'PATCH',
      path: '/api/v1/tickets/$encodedId',
      requiresAuth: true,
      body: body,
    );
    return SupportTicket.fromJson(json);
  }

  // ---------------------------------------------------------------------------
  // Internal HTTP plumbing + single-flight 401 refresh & retry
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> _requestJson({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool requiresAuth,
    bool sendOptionalBearer = false,
    bool allowRefreshRetry = true,
  }) async {
    final response = await _sendRequest(
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      requiresAuth: requiresAuth,
      sendOptionalBearer: sendOptionalBearer,
      allowRefreshRetry: allowRefreshRetry,
    );

    final decodedText = utf8.decode(response.bodyBytes);
    if (decodedText.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(decodedText);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw ApiException(
      statusCode: response.statusCode,
      code: 'invalid_response',
      message: 'La API devolvió un formato JSON inesperado.',
    );
  }

  Future<http.Response> _sendRequest({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool requiresAuth,
    bool sendOptionalBearer = false,
    bool allowRefreshRetry = true,
    String acceptHeader = 'application/json',
  }) async {
    final response = await _executeOnce(
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      includeBearer: requiresAuth || sendOptionalBearer,
      acceptHeader: acceptHeader,
    );

    if (response.statusCode == 401 &&
        requiresAuth &&
        allowRefreshRetry &&
        _tokens?.refreshToken != null) {
      final refreshed = await _tryRefreshTokens();
      if (refreshed) {
        final retryResponse = await _executeOnce(
          method: method,
          path: path,
          queryParameters: queryParameters,
          body: body,
          includeBearer: true,
          acceptHeader: acceptHeader,
        );
        if (retryResponse.statusCode >= 200 && retryResponse.statusCode < 300) {
          return retryResponse;
        }
        throw ApiException.fromHttpResponse(
          statusCode: retryResponse.statusCode,
          body: utf8.decode(retryResponse.bodyBytes),
        );
      } else {
        clearTokens();
        await onSessionExpired?.call();
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    throw ApiException.fromHttpResponse(
      statusCode: response.statusCode,
      body: utf8.decode(response.bodyBytes),
    );
  }

  Future<http.Response> _executeOnce({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool includeBearer,
    required String acceptHeader,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParameters,
    );

    final request = http.Request(method, uri);
    request.headers['Accept'] = acceptHeader;

    final accessToken = _tokens?.accessToken;
    if (includeBearer && accessToken != null && accessToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }

    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    try {
      final streamed = await _http.send(request);
      return await http.Response.fromStream(streamed);
    } catch (error) {
      throw ApiException.network(error);
    }
  }

  Future<bool> _tryRefreshTokens() async {
    final existing = _refreshInFlight;
    if (existing != null) {
      return existing;
    }

    final completer = Completer<bool>();
    _refreshInFlight = completer.future;

    try {
      final currentRefresh = _tokens?.refreshToken;
      if (currentRefresh == null || currentRefresh.isEmpty) {
        completer.complete(false);
        return false;
      }

      final response = await _executeOnce(
        method: 'POST',
        path: '/api/v1/auth/refresh',
        body: <String, dynamic>{'refresh_token': currentRefresh},
        includeBearer: false,
        acceptHeader: 'application/json',
      );

      if (response.statusCode != 200) {
        completer.complete(false);
        return false;
      }

      final decoded =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final authResponse = AuthResponse.fromJson(decoded);
      setTokens(
        AuthTokens(
          accessToken: authResponse.accessToken,
          refreshToken: authResponse.refreshToken,
        ),
      );
      await onTokensUpdated?.call(authResponse);
      completer.complete(true);
      return true;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshInFlight = null;
    }
  }
}
