import 'dart:convert';

/// Structured API error matching OpenAPI `ErrorResponse`:
/// `{"error": {"code": "...", "message": "...", "details": {...}}}`.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details,
  });

  /// Parses an HTTP error response body into an [ApiException].
  factory ApiException.fromHttpResponse({
    required int statusCode,
    required String body,
  }) {
    if (body.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          final errorObj = decoded['error'];
          if (errorObj is Map<String, dynamic>) {
            final code = errorObj['code'] as String? ?? 'api_error';
            final message =
                errorObj['message'] as String? ?? _fallbackMessage(statusCode);
            final rawDetails = errorObj['details'];
            final details = rawDetails is Map<String, dynamic>
                ? Map<String, dynamic>.unmodifiable(rawDetails)
                : null;
            return ApiException(
              statusCode: statusCode,
              code: code,
              message: message,
              details: details,
            );
          }
        }
      } catch (_) {
        // Fall through to generic status-based error below.
      }
    }

    return ApiException(
      statusCode: statusCode,
      code: _fallbackCode(statusCode),
      message: _fallbackMessage(statusCode),
    );
  }

  factory ApiException.network(Object cause) {
    return ApiException(
      statusCode: 0,
      code: 'network_error',
      message:
          'No se pudo conectar con Factory Campus API. Comprueba que el servidor esté arrancado.',
      details: <String, dynamic>{'cause': cause.toString()},
    );
  }

  final int statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isPaymentRequired => statusCode == 402;

  static String _fallbackCode(int statusCode) {
    return switch (statusCode) {
      400 => 'validation_error',
      401 => 'unauthorized',
      402 => 'payment_declined',
      403 => 'forbidden',
      404 => 'not_found',
      409 => 'conflict',
      >= 500 => 'internal_error',
      _ => 'http_error',
    };
  }

  static String _fallbackMessage(int statusCode) {
    return switch (statusCode) {
      400 => 'Solicitud no válida. Revisa los datos introducidos.',
      401 => 'Credenciales inválidas o sesión expirada.',
      402 => 'El pago ha sido rechazado por la pasarela simulada.',
      403 => 'No tienes permisos para realizar esta acción.',
      404 => 'El recurso solicitado no existe.',
      409 => 'La operación entra en conflicto con el estado actual.',
      >= 500 => 'Error interno del servidor. Inténtalo de nuevo más tarde.',
      _ => 'Error inesperado al comunicar con la API ($statusCode).',
    };
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
