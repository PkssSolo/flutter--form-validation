/// A utility or building service attached to a [Unit]
/// (e.g., Water, Electricity, Security).
///
/// The landlord chooses whether the service uses a `fixed` monthly calculation
/// or a `metered` bill, and whether it is included in the rent or billed
/// separately.
class Service {
  const Service({
    required this.id,
    required this.unitId,
    required this.name,
    required this.calculationType,
    required this.isIncludedInRent,
  });

  /// Billing calculation codes.
  static const String calculationFixed = 'fixed';
  static const String calculationMetered = 'metered';

  final String id;

  /// Foreign key referencing the parent `Unit.id`.
  final String unitId;

  /// Service name (e.g., Water, Electricity, Security).
  final String name;

  /// Calculation type code (`fixed` or `metered`).
  final String calculationType;

  /// `true` when added to / included in the rent; `false` when billed
  /// separately.
  final bool isIncludedInRent;

  bool get isFixed => calculationType == calculationFixed;
  bool get isMetered => calculationType == calculationMetered;
  bool get isSeparateBill => !isIncludedInRent;

  /// `true` when this is a fixed monthly service added to the rent.
  bool get isFixedIncludedInRent => isFixed && isIncludedInRent;

  /// `true` when this is a separate metered bill.
  bool get isSeparateMeteredBill => isMetered && !isIncludedInRent;

  Service copyWith({
    String? id,
    String? unitId,
    String? name,
    String? calculationType,
    bool? isIncludedInRent,
  }) {
    return Service(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      name: name ?? this.name,
      calculationType: calculationType ?? this.calculationType,
      isIncludedInRent: isIncludedInRent ?? this.isIncludedInRent,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Service &&
          id == other.id &&
          unitId == other.unitId &&
          name == other.name &&
          calculationType == other.calculationType &&
          isIncludedInRent == other.isIncludedInRent;

  @override
  int get hashCode =>
      Object.hash(id, unitId, name, calculationType, isIncludedInRent);
}
