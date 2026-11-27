/// A lease agreement linking a [Tenant] to a [Unit].
class Contract {
  const Contract({
    required this.id,
    required this.tenantId,
    required this.unitId,
    required this.createdAt,
    required this.startDate,
    required this.endDate,
    required this.rentAmount,
    required this.insuranceAmount,
    this.witnesses = '',
    this.specialConditions = '',
    required this.dueDate,
  });

  final String id;

  /// Foreign key referencing `Tenant.id`.
  final String tenantId;

  /// Foreign key referencing `Unit.id`.
  final String unitId;
  final DateTime createdAt;
  final DateTime startDate;
  final DateTime endDate;

  /// Periodic rent amount.
  final double rentAmount;

  /// Security / insurance deposit amount.
  final double insuranceAmount;

  /// Names or details of contract witnesses.
  final String witnesses;

  /// Additional lease terms and conditions.
  final String specialConditions;

  /// Day of the month (1–31) on which rent payment is due.
  final int dueDate;

  /// Whether the contract covers [date] (inclusive, compared by calendar day).
  bool isActiveOn(DateTime date) {
    final DateTime day = _dateOnly(date);
    final DateTime start = _dateOnly(startDate);
    final DateTime end = _dateOnly(endDate);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Whether the contract is active today.
  bool get isActive => isActiveOn(DateTime.now());

  /// Whether [date] is strictly past [endDate] (compared by calendar day).
  bool isExpiredOn(DateTime date) => _dateOnly(date).isAfter(_dateOnly(endDate));

  /// Whether the contract has expired as of today.
  bool get isExpired => isExpiredOn(DateTime.now());

  /// Whether [date] is strictly before [startDate] (compared by calendar day).
  bool isUpcomingOn(DateTime date) =>
      _dateOnly(date).isBefore(_dateOnly(startDate));

  /// Whether the contract starts in the future.
  bool get isUpcoming => isUpcomingOn(DateTime.now());

  /// Whether this contract currently reserves/occupies its unit
  /// (active now or signed for an upcoming term).
  bool get occupiesUnit => !isExpired;

  /// Total duration in calendar days between [startDate] and [endDate].
  int get durationInDays =>
      _dateOnly(endDate).difference(_dateOnly(startDate)).inDays;

  /// Approximate contract duration in full calendar months.
  int get durationInMonths {
    final int months = (endDate.year - startDate.year) * 12 +
        (endDate.month - startDate.month);
    if (months <= 0) return 0;
    return endDate.day >= startDate.day ? months : months - 1;
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Contract copyWith({
    String? id,
    String? tenantId,
    String? unitId,
    DateTime? createdAt,
    DateTime? startDate,
    DateTime? endDate,
    double? rentAmount,
    double? insuranceAmount,
    String? witnesses,
    String? specialConditions,
    int? dueDate,
  }) {
    return Contract(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      unitId: unitId ?? this.unitId,
      createdAt: createdAt ?? this.createdAt,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rentAmount: rentAmount ?? this.rentAmount,
      insuranceAmount: insuranceAmount ?? this.insuranceAmount,
      witnesses: witnesses ?? this.witnesses,
      specialConditions: specialConditions ?? this.specialConditions,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contract &&
          id == other.id &&
          tenantId == other.tenantId &&
          unitId == other.unitId &&
          createdAt == other.createdAt &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          rentAmount == other.rentAmount &&
          insuranceAmount == other.insuranceAmount &&
          witnesses == other.witnesses &&
          specialConditions == other.specialConditions &&
          dueDate == other.dueDate;

  @override
  int get hashCode => Object.hash(
        id,
        tenantId,
        unitId,
        createdAt,
        startDate,
        endDate,
        rentAmount,
        insuranceAmount,
        witnesses,
        specialConditions,
        dueDate,
      );
}
