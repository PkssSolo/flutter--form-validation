/// Settlement status derived from a [Payment]'s `remainingBalance`.
enum PaymentStatus {
  /// Paid in full (`remainingBalance == 0`).
  paid,

  /// Partially paid (`remainingBalance > 0`).
  partial,

  /// Overpaid / paid in advance (`remainingBalance < 0`).
  advance,
}

/// A payment recorded against a [Contract].
///
/// Supports full payments, partial payments
/// (`remainingBalance = totalAmountDue - amountPaid > 0`), and advance
/// payments (`remainingBalance < 0` credit or paid before due date).
class Payment {
  const Payment({
    required this.id,
    required this.contractId,
    required this.amountPaid,
    required this.totalAmountDue,
    required this.remainingBalance,
    required this.paymentDate,
    required this.paymentMethod,
    this.referenceNumber,
    required this.paymentType,
  });

  /// Creates a [Payment] and automatically computes [remainingBalance] from
  /// `totalAmountDue - amountPaid`.
  factory Payment.create({
    required String id,
    required String contractId,
    required double amountPaid,
    required double totalAmountDue,
    required DateTime paymentDate,
    required String paymentMethod,
    String? referenceNumber,
    required String paymentType,
  }) {
    return Payment(
      id: id,
      contractId: contractId,
      amountPaid: amountPaid,
      totalAmountDue: totalAmountDue,
      remainingBalance: calculateRemainingBalance(
        totalAmountDue: totalAmountDue,
        amountPaid: amountPaid,
      ),
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      referenceNumber: referenceNumber,
      paymentType: paymentType,
    );
  }

  /// Payment method codes.
  static const String methodCash = 'cash';
  static const String methodEWallet = 'e_wallet';

  /// Payment type codes.
  static const String typeRent = 'rent';
  static const String typeDeposit = 'deposit';
  static const String typeService = 'service';

  /// Payment status codes.
  static const String statusPaid = 'paid';
  static const String statusPartial = 'partial';
  static const String statusAdvance = 'advance';

  final String id;

  /// Foreign key referencing `Contract.id`.
  final String contractId;

  /// Amount actually paid by the tenant in this transaction.
  final double amountPaid;

  /// Total amount due for this charge / billing period.
  final double totalAmountDue;

  /// `totalAmountDue - amountPaid`.
  /// - `> 0`: partial payment (still owed)
  /// - `== 0`: paid in full
  /// - `< 0`: advance payment / credit balance
  final double remainingBalance;
  final DateTime paymentDate;

  /// Payment method code (`cash` or `e_wallet`).
  final String paymentMethod;

  /// Optional receipt or electronic transfer reference number.
  final String? referenceNumber;

  /// Payment type code (`rent`, `deposit`, or `service`).
  final String paymentType;

  /// Calculates `totalAmountDue - amountPaid`, rounded to 2 decimal places to
  /// prevent floating-point drift.
  static double calculateRemainingBalance({
    required double totalAmountDue,
    required double amountPaid,
  }) {
    final double raw = totalAmountDue - amountPaid;
    final double rounded = (raw * 100).roundToDouble() / 100;
    return rounded == 0 ? 0.0 : rounded;
  }

  /// Returns a copy with [remainingBalance] recalculated from
  /// [totalAmountDue] and [amountPaid].
  Payment withCalculatedBalance() => copyWith(
        remainingBalance: calculateRemainingBalance(
          totalAmountDue: totalAmountDue,
          amountPaid: amountPaid,
        ),
      );

  PaymentStatus get status {
    if (remainingBalance > 0) return PaymentStatus.partial;
    if (remainingBalance < 0) return PaymentStatus.advance;
    return PaymentStatus.paid;
  }

  /// Stable status code (`paid`, `partial`, or `advance`).
  String get statusCode {
    switch (status) {
      case PaymentStatus.paid:
        return statusPaid;
      case PaymentStatus.partial:
        return statusPartial;
      case PaymentStatus.advance:
        return statusAdvance;
    }
  }

  bool get isPaid => status == PaymentStatus.paid;
  bool get isPartial => status == PaymentStatus.partial;
  bool get isAdvance => status == PaymentStatus.advance;

  /// `true` when nothing remains owed (`paid` or `advance`).
  bool get isSettled => remainingBalance <= 0;

  /// Outstanding amount still owed (`0` if fully paid or overpaid).
  double get pendingAmount => remainingBalance > 0 ? remainingBalance : 0.0;

  /// Advance credit amount when `amountPaid > totalAmountDue`, else `0`.
  double get advanceCredit => remainingBalance < 0 ? -remainingBalance : 0.0;

  /// Whether this payment was recorded strictly before [scheduledDueDate]
  /// (calendar-day comparison) — supports date-based advance payment detection.
  bool isPaidBeforeDueDate(DateTime scheduledDueDate) {
    final DateTime paidDay =
        DateTime(paymentDate.year, paymentDate.month, paymentDate.day);
    final DateTime dueDay = DateTime(
      scheduledDueDate.year,
      scheduledDueDate.month,
      scheduledDueDate.day,
    );
    return paidDay.isBefore(dueDay);
  }

  /// Returns a copy with the given fields replaced. [referenceNumber] is a
  /// callback so it can be explicitly cleared with `() => null`.
  Payment copyWith({
    String? id,
    String? contractId,
    double? amountPaid,
    double? totalAmountDue,
    double? remainingBalance,
    DateTime? paymentDate,
    String? paymentMethod,
    String? Function()? referenceNumber,
    String? paymentType,
  }) {
    return Payment(
      id: id ?? this.id,
      contractId: contractId ?? this.contractId,
      amountPaid: amountPaid ?? this.amountPaid,
      totalAmountDue: totalAmountDue ?? this.totalAmountDue,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNumber:
          referenceNumber != null ? referenceNumber() : this.referenceNumber,
      paymentType: paymentType ?? this.paymentType,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payment &&
          id == other.id &&
          contractId == other.contractId &&
          amountPaid == other.amountPaid &&
          totalAmountDue == other.totalAmountDue &&
          remainingBalance == other.remainingBalance &&
          paymentDate == other.paymentDate &&
          paymentMethod == other.paymentMethod &&
          referenceNumber == other.referenceNumber &&
          paymentType == other.paymentType;

  @override
  int get hashCode => Object.hash(
        id,
        contractId,
        amountPaid,
        totalAmountDue,
        remainingBalance,
        paymentDate,
        paymentMethod,
        referenceNumber,
        paymentType,
      );
}
