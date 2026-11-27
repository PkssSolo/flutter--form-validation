/// A real-estate property owned or managed by the landlord.
class Property {
  const Property({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    this.status = statusAvailable,
    required this.zoneId,
    required this.createdAt,
  });

  /// Property type codes.
  static const String typeCommercial = 'commercial';
  static const String typeResidential = 'residential';

  /// Occupancy status codes.
  static const String statusAvailable = 'available';
  static const String statusRented = 'rented';

  final String id;
  final String name;

  /// Property type code (`commercial` or `residential`).
  final String type;
  final String? description;

  /// Occupancy status code (`available` or `rented`).
  final String status;

  /// Location / zone identifier of the property.
  final String zoneId;
  final DateTime createdAt;

  bool get isAvailable => status == statusAvailable;
  bool get isRented => status == statusRented;
  bool get isCommercial => type == typeCommercial;
  bool get isResidential => type == typeResidential;

  /// Returns a copy with the given fields replaced. [description] is a
  /// callback so it can be explicitly cleared with `() => null`.
  Property copyWith({
    String? id,
    String? name,
    String? type,
    String? Function()? description,
    String? status,
    String? zoneId,
    DateTime? createdAt,
  }) {
    return Property(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description != null ? description() : this.description,
      status: status ?? this.status,
      zoneId: zoneId ?? this.zoneId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Property &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          description == other.description &&
          status == other.status &&
          zoneId == other.zoneId &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        type,
        description,
        status,
        zoneId,
        createdAt,
      );
}
