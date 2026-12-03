/// Pure Dart monetary formatting and strict integer-cent invariants.
///
/// Zero Flutter imports: all monetary values across Factory Campus are strictly
/// represented as integer cents (`int`), never floating-point `double`.
library;

const String _nbsp = '\u00A0';

/// Formats integer EUR cents in Spanish (`es-ES`) notation.
///
/// Examples:
/// - `49900` -> `"499,00\u00A0€"`
/// - `129950` -> `"1.299,50\u00A0€"`
/// - `0` -> `"0,00\u00A0€"`
/// - `-5000` -> `"-50,00\u00A0€"`
String formatCentsEs(
  int cents, {
  String currencySymbol = '€',
  bool nonBreakingSpace = true,
}) {
  final isNegative = cents < 0;
  final absCents = cents.abs();
  final euros = absCents ~/ 100;
  final remainderCents = absCents % 100;

  final eurosFormatted = _formatThousandsEs(euros);
  final centsFormatted = remainderCents.toString().padLeft(2, '0');
  final sign = isNegative ? '-' : '';
  final separator = nonBreakingSpace ? _nbsp : ' ';

  return '$sign$eurosFormatted,$centsFormatted$separator$currencySymbol';
}

String _formatThousandsEs(int value) {
  final digits = value.toString();
  if (digits.length <= 3) {
    return digits;
  }

  final buffer = StringBuffer();
  final firstGroupLength = digits.length % 3;
  var index = 0;

  if (firstGroupLength > 0) {
    buffer.write(digits.substring(0, firstGroupLength));
    index = firstGroupLength;
    if (index < digits.length) {
      buffer.write('.');
    }
  }

  while (index < digits.length) {
    buffer.write(digits.substring(index, index + 3));
    index += 3;
    if (index < digits.length) {
      buffer.write('.');
    }
  }

  return buffer.toString();
}

/// Validates that a decoded JSON value for a `*_cents` field is strictly an `int`.
///
/// Rejects `double`, `String`, `null`, or any other type to enforce the
/// Factory Campus integer-cent monetary invariant.
int parseStrictCents(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  throw FormatException(
    'Expected integer cents for "$fieldName", got ${value.runtimeType} ($value).',
  );
}

/// Validates that a nullable JSON value for a `*_cents` field is `null` or `int`.
int? parseNullableStrictCents(Object? value, String fieldName) {
  if (value == null) {
    return null;
  }
  return parseStrictCents(value, fieldName);
}

/// Asserts that a monetary cent amount is non-negative.
void assertNonNegativeCents(int cents, String fieldName) {
  if (cents < 0) {
    throw ArgumentError.value(
      cents,
      fieldName,
      'Monetary cents amount cannot be negative.',
    );
  }
}
