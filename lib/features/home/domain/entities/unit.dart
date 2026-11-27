/// A rentable unit or section belonging to a [Property] (e.g., Apt 1, Shop A).
class Unit {
  const Unit({
    required this.id,
    required this.propertyId,
    required this.name,
    this.standard = standardRegular,
    this.status = statusAvailable,
  });

  /// Unit standard tier codes.
  static const String standardRegular = 'standard';
  static const String standardVip = 'vip';

  /// Occupancy status codes.
  static const String statusAvailable = 'available';
  static const String statusRented = 'rented';

  final String id;

  /// Foreign key referencing the parent `Property.id`.
  final String propertyId;
  final String name;

  /// Unit tier code (`standard` or `vip`).
  final String standard;

  /// Occupancy status code (`available` or `rented`).
  final String status;

  bool get isAvailable => status == statusAvailable;
  bool get isRented => status == statusRented;
  bool get isVip => standard == standardVip;
  bool get isStandard => standard == standardRegular;

  Unit copyWith({
    String? id,
    String? propertyId,
    String? name,
    String? standard,
    String? status,
  }) {
    return Unit(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      name: name ?? this.name,
      standard: standard ?? this.standard,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Unit &&
          id == other.id &&
          propertyId == other.propertyId &&
          name == other.name &&
          standard == other.standard &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, propertyId, name, standard, status);
}
