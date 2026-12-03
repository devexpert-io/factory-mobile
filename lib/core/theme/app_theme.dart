import 'package:material_ui/material_ui.dart';

import '../api/models/enums.dart';

/// Exact Section 9 Visual Design System palette shared with `factory-web`.
class AppColors {
  AppColors._();

  static const Color primary600 = Color(0xFF2563EB);
  static const Color primary700 = Color(0xFF1D4ED8);
  static const Color primary50 = Color(0xFFEFF6FF);

  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentTealSoft = Color(0xFFF0FDFA);

  static const Color canvas = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);

  static const Color borderDefault = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  static const Color dangerText = Color(0xFFB91C1C);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color dangerBorder = Color(0xFFFECACA);

  static const Color successText = Color(0xFF15803D);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color successBorder = Color(0xFFBBF7D0);

  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningBorder = Color(0xFFFDE68A);

  static const Color infoText = Color(0xFF1D4ED8);
  static const Color infoBg = Color(0xFFDBEAFE);
  static const Color infoBorder = Color(0xFFBFDBFE);

  static const Color neutralText = Color(0xFF334155);
  static const Color neutralBg = Color(0xFFF1F5F9);
  static const Color neutralBorder = Color(0xFFCBD5E1);
}

/// Semantic badge tone aligned with Section 9.2.
enum StatusTone { success, warning, info, danger, neutral }

class StatusPalette {
  const StatusPalette({
    required this.text,
    required this.background,
    required this.border,
  });

  final Color text;
  final Color background;
  final Color border;

  static StatusPalette forTone(StatusTone tone) {
    return switch (tone) {
      StatusTone.success => const StatusPalette(
          text: AppColors.successText,
          background: AppColors.successBg,
          border: AppColors.successBorder,
        ),
      StatusTone.warning => const StatusPalette(
          text: AppColors.warningText,
          background: AppColors.warningBg,
          border: AppColors.warningBorder,
        ),
      StatusTone.info => const StatusPalette(
          text: AppColors.infoText,
          background: AppColors.infoBg,
          border: AppColors.infoBorder,
        ),
      StatusTone.danger => const StatusPalette(
          text: AppColors.dangerText,
          background: AppColors.dangerBg,
          border: AppColors.dangerBorder,
        ),
      StatusTone.neutral => const StatusPalette(
          text: AppColors.neutralText,
          background: AppColors.neutralBg,
          border: AppColors.neutralBorder,
        ),
    };
  }
}

/// Design tokens and Material 3 theme builder for Factory Campus.
class FactoryCampusTheme {
  FactoryCampusTheme._();

  static const double cardRadius = 12;
  static const double controlRadius = 8;
  static const double pillRadius = 9999;

  static const String monoFontFamily = 'JetBrains Mono';
  static const List<String> monoFontFallback = <String>[
    'ui-monospace',
    'SFMono-Regular',
    'Menlo',
    'Consolas',
    'monospace',
  ];

  static const TextStyle monoStyle = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );

  static const TextStyle tabularNumberStyle = TextStyle(
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static ThemeData build() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary600,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primary50,
      onPrimaryContainer: AppColors.primary700,
      secondary: AppColors.accentTeal,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.accentTealSoft,
      onSecondaryContainer: AppColors.accentTeal,
      tertiary: AppColors.primary700,
      onTertiary: Colors.white,
      error: AppColors.dangerText,
      onError: Colors.white,
      errorContainer: AppColors.dangerBg,
      onErrorContainer: AppColors.dangerText,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surfaceSubtle,
      surfaceContainer: AppColors.surfaceSubtle,
      surfaceContainerHigh: AppColors.borderDefault,
      surfaceContainerHighest: AppColors.borderStrong,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderStrong,
      outlineVariant: AppColors.borderDefault,
      shadow: Color(0x0A0F172A),
      scrim: Color(0x660F172A),
      inverseSurface: AppColors.textPrimary,
      onInverseSurface: AppColors.canvas,
      inversePrimary: Color(0xFF93C5FD),
    );

    const textTheme = TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.48,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        height: 26 / 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.18,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDefault,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          height: 26 / 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.18,
          color: AppColors.textPrimary,
        ),
        shape: Border(
          bottom: BorderSide(color: AppColors.borderDefault),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.borderDefault),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary600,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.borderDefault,
          disabledForegroundColor: AppColors.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary600,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: AppColors.primary600, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: AppColors.dangerText),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary50,
        side: const BorderSide(color: AppColors.borderDefault),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(pillRadius),
        ),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary700,
        ),
        checkmarkColor: AppColors.primary600,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary50,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.primary600 : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary600 : AppColors.textSecondary,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary50,
        selectedIconTheme: IconThemeData(color: AppColors.primary600),
        unselectedIconTheme: IconThemeData(color: AppColors.textSecondary),
        selectedLabelTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary600,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.borderDefault),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
    );
  }
}

/// Parses hex colors like `#2563EB` safely into Flutter [Color].
Color parseHexColor(String hex, {Color fallback = AppColors.primary600}) {
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed != null) {
      return Color(parsed);
    }
  }
  return fallback;
}

/// Spanish UI labels and semantic tones aligned with Section 9.2.
class SpanishLabels {
  SpanishLabels._();

  static const List<String> _monthsEs = <String>[
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String formatDateEs(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day} ${_monthsEs[local.month - 1]} ${local.year}';
  }

  static String formatDateTimeEs(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${_monthsEs[local.month - 1]} ${local.year} · $hh:$mm';
  }

  static String formatIsoDateEs(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) {
      return isoDate;
    }
    return '${parsed.day} ${_monthsEs[parsed.month - 1]} ${parsed.year}';
  }

  static String roleLabel(UserRole role) => switch (role) {
        UserRole.student => 'Alumna / Alumno',
        UserRole.instructor => 'Profesor',
        UserRole.admin => 'Administración',
      };

  static (String, StatusTone) courseLevel(CourseLevel level) => switch (level) {
        CourseLevel.beginner => ('Inicial', StatusTone.info),
        CourseLevel.intermediate => ('Intermedio', StatusTone.info),
        CourseLevel.advanced => ('Avanzado', StatusTone.danger),
      };

  static (String, StatusTone) editionStatus(EditionStatus status) =>
      switch (status) {
        EditionStatus.active => ('Activa', StatusTone.success),
        EditionStatus.upcoming => ('Próxima', StatusTone.warning),
        EditionStatus.completed => ('Completado', StatusTone.success),
        EditionStatus.archived => ('Archivada', StatusTone.neutral),
      };

  static (String, StatusTone) enrollmentStatus(EnrollmentStatus status) =>
      switch (status) {
        EnrollmentStatus.active => ('Activa', StatusTone.success),
        EnrollmentStatus.completed => ('Completado', StatusTone.success),
        EnrollmentStatus.revoked => ('Revocada', StatusTone.danger),
      };

  static (String, StatusTone) orderStatus(OrderStatus status) =>
      switch (status) {
        OrderStatus.paid => ('Pagado', StatusTone.success),
        OrderStatus.partiallyPaid => ('Pago parcial', StatusTone.warning),
        OrderStatus.pending => ('Pendiente', StatusTone.warning),
        OrderStatus.failed => ('Fallido', StatusTone.danger),
        OrderStatus.refunded => ('Reembolsado', StatusTone.neutral),
      };

  static (String, StatusTone) installmentStatus(InstallmentStatus status) =>
      switch (status) {
        InstallmentStatus.paid => ('Pagado', StatusTone.success),
        InstallmentStatus.scheduled => ('Programada', StatusTone.warning),
        InstallmentStatus.cancelled => ('Cancelada', StatusTone.neutral),
        InstallmentStatus.refunded => ('Reembolsado', StatusTone.neutral),
      };

  static (String, StatusTone) ticketStatus(TicketStatus status) =>
      switch (status) {
        TicketStatus.open => ('Abierto', StatusTone.info),
        TicketStatus.inProgress => ('En curso', StatusTone.warning),
        TicketStatus.resolved => ('Resuelto', StatusTone.success),
        TicketStatus.closed => ('Cerrado', StatusTone.neutral),
      };

  static (String, StatusTone) ticketPriority(TicketPriority priority) =>
      switch (priority) {
        TicketPriority.low => ('Baja', StatusTone.neutral),
        TicketPriority.normal => ('Normal', StatusTone.neutral),
        TicketPriority.high => ('Alta', StatusTone.danger),
      };

  static String ticketCategoryLabel(TicketCategory category) =>
      switch (category) {
        TicketCategory.billing => 'Facturación',
        TicketCategory.technical => 'Técnico',
        TicketCategory.content => 'Contenido',
        TicketCategory.certificate => 'Certificado',
        TicketCategory.other => 'Otro',
      };

  static String paymentPlanLabel(PaymentPlan plan) => switch (plan) {
        PaymentPlan.single => 'Pago único',
        PaymentPlan.installments3 => '3 cuotas (+5 %)',
      };
}
