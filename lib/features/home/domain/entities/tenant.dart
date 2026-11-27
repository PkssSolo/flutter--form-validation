/// A tenant record managed by the landlord.
///
/// Tenants do not log in or use the app; this is purely a domain data model.
class Tenant {
  const Tenant({
    required this.id,
    required this.name,
    required this.phone,
    required this.familyCount,
    required this.job,
    this.guarantees = '',
  });

  final String id;
  final String name;
  final String phone;

  /// Number of family members / occupants associated with the tenant.
  final int familyCount;

  /// Tenant's occupation or profession.
  final String job;

  /// Recorded guarantees, collaterals, or guarantor details.
  final String guarantees;

  bool get hasGuarantees => guarantees.trim().isNotEmpty;

  Tenant copyWith({
    String? id,
    String? name,
    String? phone,
    int? familyCount,
    String? job,
    String? guarantees,
  }) {
    return Tenant(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      familyCount: familyCount ?? this.familyCount,
      job: job ?? this.job,
      guarantees: guarantees ?? this.guarantees,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tenant &&
          id == other.id &&
          name == other.name &&
          phone == other.phone &&
          familyCount == other.familyCount &&
          job == other.job &&
          guarantees == other.guarantees;

  @override
  int get hashCode => Object.hash(id, name, phone, familyCount, job, guarantees);
}
