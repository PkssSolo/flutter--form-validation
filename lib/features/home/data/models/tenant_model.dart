import 'package:ejari/features/home/domain/entities/tenant.dart';

/// Hive-persisted representation of [Tenant].
///
/// Serialized by `TenantModelAdapter` (typeId 2).
class TenantModel extends Tenant {
  const TenantModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.familyCount,
    required super.job,
    super.guarantees = '',
  });

  factory TenantModel.fromEntity(Tenant entity) {
    if (entity is TenantModel) return entity;
    return TenantModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      familyCount: entity.familyCount,
      job: entity.job,
      guarantees: entity.guarantees,
    );
  }

  Tenant toEntity() => Tenant(
        id: id,
        name: name,
        phone: phone,
        familyCount: familyCount,
        job: job,
        guarantees: guarantees,
      );

  factory TenantModel.fromMap(Map<String, dynamic> map) {
    return TenantModel(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String? ?? '',
      familyCount: (map['familyCount'] as num? ?? 0).toInt(),
      job: map['job'] as String? ?? '',
      guarantees: map['guarantees'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'familyCount': familyCount,
      'job': job,
      'guarantees': guarantees,
    };
  }
}
