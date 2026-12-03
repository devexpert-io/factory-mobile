import '../../money/money.dart';
import 'enrollment.dart';
import 'enums.dart';

/// Discount coupon aligned with OpenAPI `Coupon`.
class Coupon {
  const Coupon({
    required this.id,
    required this.code,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.minOrderCents,
    this.maxUses,
    required this.currentUses,
    required this.active,
    this.expiresAt,
    required this.createdAt,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'] as String,
      code: json['code'] as String,
      description: json['description'] as String,
      discountType: DiscountType.fromApi(json['discount_type'] as String),
      discountValue: parseStrictCents(json['discount_value'], 'discount_value'),
      minOrderCents:
          parseStrictCents(json['min_order_cents'], 'min_order_cents'),
      maxUses: json['max_uses'] as int?,
      currentUses: json['current_uses'] as int,
      active: json['active'] as bool,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String code;
  final String description;
  final DiscountType discountType;
  final int discountValue;
  final int minOrderCents;
  final int? maxUses;
  final int currentUses;
  final bool active;
  final DateTime? expiresAt;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'code': code,
        'description': description,
        'discount_type': discountType.apiValue,
        'discount_value': discountValue,
        'min_order_cents': minOrderCents,
        'max_uses': maxUses,
        'current_uses': currentUses,
        'active': active,
        'expires_at': expiresAt?.toUtc().toIso8601String(),
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}

/// Coupon preview & validation response aligned with OpenAPI `CouponValidationResponse`.
class CouponValidationResponse {
  const CouponValidationResponse({
    required this.valid,
    this.couponCode,
    this.reason,
    required this.subtotalCents,
    required this.discountCents,
    required this.surchargeCents,
    required this.totalCents,
    required this.currency,
    required this.installmentAmountsCents,
  });

  factory CouponValidationResponse.fromJson(Map<String, dynamic> json) {
    final rawInstallments = json['installment_amounts_cents'] as List<dynamic>;
    return CouponValidationResponse(
      valid: json['valid'] as bool,
      couponCode: json['coupon_code'] as String?,
      reason: json['reason'] as String?,
      subtotalCents: parseStrictCents(json['subtotal_cents'], 'subtotal_cents'),
      discountCents: parseStrictCents(json['discount_cents'], 'discount_cents'),
      surchargeCents:
          parseStrictCents(json['surcharge_cents'], 'surcharge_cents'),
      totalCents: parseStrictCents(json['total_cents'], 'total_cents'),
      currency: json['currency'] as String,
      installmentAmountsCents: rawInstallments
          .asMap()
          .entries
          .map(
            (e) => parseStrictCents(
              e.value,
              'installment_amounts_cents[${e.key}]',
            ),
          )
          .toList(growable: false),
    );
  }

  final bool valid;
  final String? couponCode;
  final String? reason;
  final int subtotalCents;
  final int discountCents;
  final int surchargeCents;
  final int totalCents;
  final String currency;
  final List<int> installmentAmountsCents;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'valid': valid,
        'coupon_code': couponCode,
        'reason': reason,
        'subtotal_cents': subtotalCents,
        'discount_cents': discountCents,
        'surcharge_cents': surchargeCents,
        'total_cents': totalCents,
        'currency': currency,
        'installment_amounts_cents': installmentAmountsCents,
      };
}

/// Single payment installment aligned with OpenAPI `PaymentInstallment`.
class PaymentInstallment {
  const PaymentInstallment({
    required this.id,
    required this.orderId,
    required this.installmentNumber,
    required this.amountCents,
    required this.dueDate,
    required this.status,
    this.paidAt,
    this.paymentReference,
  });

  factory PaymentInstallment.fromJson(Map<String, dynamic> json) {
    return PaymentInstallment(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      installmentNumber: json['installment_number'] as int,
      amountCents: parseStrictCents(json['amount_cents'], 'amount_cents'),
      dueDate: json['due_date'] as String,
      status: InstallmentStatus.fromApi(json['status'] as String),
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      paymentReference: json['payment_reference'] as String?,
    );
  }

  final String id;
  final String orderId;
  final int installmentNumber;
  final int amountCents;
  final String dueDate;
  final InstallmentStatus status;
  final DateTime? paidAt;
  final String? paymentReference;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'order_id': orderId,
        'installment_number': installmentNumber,
        'amount_cents': amountCents,
        'due_date': dueDate,
        'status': status.apiValue,
        'paid_at': paidAt?.toUtc().toIso8601String(),
        'payment_reference': paymentReference,
      };
}

/// Order summary aligned with OpenAPI `OrderSummary`.
class Order {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.buyerName,
    required this.buyerEmail,
    required this.courseId,
    required this.courseTitle,
    required this.editionId,
    required this.editionName,
    this.couponCode,
    required this.paymentPlan,
    required this.subtotalCents,
    required this.discountCents,
    required this.surchargeCents,
    required this.totalCents,
    required this.paidCents,
    required this.refundedCents,
    required this.refundableCents,
    required this.currency,
    required this.status,
    this.invoiceNumber,
    required this.canFullRefund,
    this.refundReason,
    this.refundedAt,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String,
      userId: json['user_id'] as String,
      buyerName: json['buyer_name'] as String,
      buyerEmail: json['buyer_email'] as String,
      courseId: json['course_id'] as String,
      courseTitle: json['course_title'] as String,
      editionId: json['edition_id'] as String,
      editionName: json['edition_name'] as String,
      couponCode: json['coupon_code'] as String?,
      paymentPlan: PaymentPlan.fromApi(json['payment_plan'] as String),
      subtotalCents: parseStrictCents(json['subtotal_cents'], 'subtotal_cents'),
      discountCents: parseStrictCents(json['discount_cents'], 'discount_cents'),
      surchargeCents:
          parseStrictCents(json['surcharge_cents'], 'surcharge_cents'),
      totalCents: parseStrictCents(json['total_cents'], 'total_cents'),
      paidCents: parseStrictCents(json['paid_cents'], 'paid_cents'),
      refundedCents: parseStrictCents(json['refunded_cents'], 'refunded_cents'),
      refundableCents:
          parseStrictCents(json['refundable_cents'], 'refundable_cents'),
      currency: json['currency'] as String,
      status: OrderStatus.fromApi(json['status'] as String),
      invoiceNumber: json['invoice_number'] as String?,
      canFullRefund: json['can_full_refund'] as bool,
      refundReason: json['refund_reason'] as String?,
      refundedAt: json['refunded_at'] != null
          ? DateTime.parse(json['refunded_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String orderNumber;
  final String userId;
  final String buyerName;
  final String buyerEmail;
  final String courseId;
  final String courseTitle;
  final String editionId;
  final String editionName;
  final String? couponCode;
  final PaymentPlan paymentPlan;
  final int subtotalCents;
  final int discountCents;
  final int surchargeCents;
  final int totalCents;
  final int paidCents;
  final int refundedCents;
  final int refundableCents;
  final String currency;
  final OrderStatus status;
  final String? invoiceNumber;
  final bool canFullRefund;
  final String? refundReason;
  final DateTime? refundedAt;
  final DateTime createdAt;

  int get remainingCents =>
      totalCents > paidCents ? totalCents - paidCents : 0;

  bool get hasInvoice =>
      invoiceNumber != null &&
      (status == OrderStatus.paid ||
          status == OrderStatus.partiallyPaid ||
          status == OrderStatus.refunded);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'order_number': orderNumber,
        'user_id': userId,
        'buyer_name': buyerName,
        'buyer_email': buyerEmail,
        'course_id': courseId,
        'course_title': courseTitle,
        'edition_id': editionId,
        'edition_name': editionName,
        'coupon_code': couponCode,
        'payment_plan': paymentPlan.apiValue,
        'subtotal_cents': subtotalCents,
        'discount_cents': discountCents,
        'surcharge_cents': surchargeCents,
        'total_cents': totalCents,
        'paid_cents': paidCents,
        'refunded_cents': refundedCents,
        'refundable_cents': refundableCents,
        'currency': currency,
        'status': status.apiValue,
        'invoice_number': invoiceNumber,
        'can_full_refund': canFullRefund,
        'refund_reason': refundReason,
        'refunded_at': refundedAt?.toUtc().toIso8601String(),
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}

/// Full order detail aligned with OpenAPI `OrderDetail`.
class OrderDetail extends Order {
  const OrderDetail({
    required super.id,
    required super.orderNumber,
    required super.userId,
    required super.buyerName,
    required super.buyerEmail,
    required super.courseId,
    required super.courseTitle,
    required super.editionId,
    required super.editionName,
    super.couponCode,
    required super.paymentPlan,
    required super.subtotalCents,
    required super.discountCents,
    required super.surchargeCents,
    required super.totalCents,
    required super.paidCents,
    required super.refundedCents,
    required super.refundableCents,
    required super.currency,
    required super.status,
    super.invoiceNumber,
    required super.canFullRefund,
    super.refundReason,
    super.refundedAt,
    required super.createdAt,
    this.enrollmentId,
    required this.installments,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final base = Order.fromJson(json);
    final rawInstallments = json['installments'] as List<dynamic>;
    return OrderDetail(
      id: base.id,
      orderNumber: base.orderNumber,
      userId: base.userId,
      buyerName: base.buyerName,
      buyerEmail: base.buyerEmail,
      courseId: base.courseId,
      courseTitle: base.courseTitle,
      editionId: base.editionId,
      editionName: base.editionName,
      couponCode: base.couponCode,
      paymentPlan: base.paymentPlan,
      subtotalCents: base.subtotalCents,
      discountCents: base.discountCents,
      surchargeCents: base.surchargeCents,
      totalCents: base.totalCents,
      paidCents: base.paidCents,
      refundedCents: base.refundedCents,
      refundableCents: base.refundableCents,
      currency: base.currency,
      status: base.status,
      invoiceNumber: base.invoiceNumber,
      canFullRefund: base.canFullRefund,
      refundReason: base.refundReason,
      refundedAt: base.refundedAt,
      createdAt: base.createdAt,
      enrollmentId: json['enrollment_id'] as String?,
      installments: rawInstallments
          .map(
            (item) =>
                PaymentInstallment.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final String? enrollmentId;
  final List<PaymentInstallment> installments;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        ...super.toJson(),
        'enrollment_id': enrollmentId,
        'installments':
            installments.map((i) => i.toJson()).toList(growable: false),
      };
}

/// Checkout response aligned with OpenAPI `CheckoutResponse`.
class CheckoutResponse {
  const CheckoutResponse({
    required this.order,
    required this.enrollment,
  });

  factory CheckoutResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutResponse(
      order: OrderDetail.fromJson(json['order'] as Map<String, dynamic>),
      enrollment:
          Enrollment.fromJson(json['enrollment'] as Map<String, dynamic>),
    );
  }

  final OrderDetail order;
  final Enrollment enrollment;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order': order.toJson(),
        'enrollment': enrollment.toJson(),
      };
}

/// Order list response aligned with OpenAPI `OrderListResponse`.
class OrderListResponse {
  const OrderListResponse({required this.items, required this.total});

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return OrderListResponse(
      items: rawItems
          .map((item) => Order.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      total: json['total'] as int,
    );
  }

  final List<Order> items;
  final int total;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((o) => o.toJson()).toList(growable: false),
        'total': total,
      };
}

/// Legacy sequential invoice receipt from `internal/legacy/invoicing/`.
///
/// Supports both JSON serialization (matching `013_legacy_invoices.sql`) and
/// plain-text parsing of `GET /api/v1/orders/{orderId}/invoice`.
class LegacyInvoice {
  const LegacyInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.orderId,
    required this.customerName,
    required this.customerEmail,
    required this.subtotalBaseCents,
    required this.vatRatePercent,
    required this.vatCents,
    required this.totalCents,
    required this.issuedAt,
    required this.rawText,
  });

  factory LegacyInvoice.fromJson(Map<String, dynamic> json) {
    return LegacyInvoice(
      id: json['id'] as String,
      invoiceNumber: json['invoice_number'] as String,
      orderId: json['order_id'] as String,
      customerName: json['customer_name'] as String,
      customerEmail: json['customer_email'] as String,
      subtotalBaseCents: parseStrictCents(
        json['subtotal_base_cents'],
        'subtotal_base_cents',
      ),
      vatRatePercent: json['vat_rate_percent'] as int,
      vatCents: parseStrictCents(json['vat_cents'], 'vat_cents'),
      totalCents: parseStrictCents(json['total_cents'], 'total_cents'),
      issuedAt: DateTime.parse(json['issued_at'] as String),
      rawText: json['raw_text'] as String,
    );
  }

  /// Builds a [LegacyInvoice] from the `text/plain` body of
  /// `GET /api/v1/orders/{orderId}/invoice`, deriving VAT breakdown with
  /// exact integer arithmetic when combined with order metadata.
  factory LegacyInvoice.fromPlainText({
    required String rawText,
    required String orderId,
    Order? order,
  }) {
    final invoiceNumberMatch =
        RegExp(r'N[úu]mero:\s*(\S+)').firstMatch(rawText);
    final totalCents = order?.totalCents ??
        _parseEurCentsFromLine(rawText, 'TOTAL:') ??
        0;
    final vat = VatBreakdown.fromGrossTotalCents(totalCents);
    final baseCents =
        _parseEurCentsFromLine(rawText, 'Base imp.:') ?? vat.subtotalBaseCents;
    final vatCents =
        _parseEurCentsFromLine(rawText, 'IVA (21%):') ?? vat.vatCents;

    return LegacyInvoice(
      id: 'inv_$orderId',
      invoiceNumber:
          invoiceNumberMatch?.group(1) ?? order?.invoiceNumber ?? 'FC-DEMO',
      orderId: orderId,
      customerName: order?.buyerName ?? '',
      customerEmail: order?.buyerEmail ?? '',
      subtotalBaseCents: baseCents,
      vatRatePercent: 21,
      vatCents: vatCents,
      totalCents: totalCents,
      issuedAt: order?.createdAt ?? DateTime.now().toUtc(),
      rawText: rawText,
    );
  }

  final String id;
  final String invoiceNumber;
  final String orderId;
  final String customerName;
  final String customerEmail;
  final int subtotalBaseCents;
  final int vatRatePercent;
  final int vatCents;
  final int totalCents;
  final DateTime issuedAt;
  final String rawText;

  static int? _parseEurCentsFromLine(String text, String prefix) {
    final escaped = RegExp.escape(prefix);
    final match = RegExp('$escaped\\s*([0-9.]+),([0-9]{2})').firstMatch(text);
    if (match == null) {
      return null;
    }
    final euros = int.parse(match.group(1)!.replaceAll('.', ''));
    final cents = int.parse(match.group(2)!);
    return euros * 100 + cents;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'invoice_number': invoiceNumber,
        'order_id': orderId,
        'customer_name': customerName,
        'customer_email': customerEmail,
        'subtotal_base_cents': subtotalBaseCents,
        'vat_rate_percent': vatRatePercent,
        'vat_cents': vatCents,
        'total_cents': totalCents,
        'issued_at': issuedAt.toUtc().toIso8601String(),
        'raw_text': rawText,
      };
}
