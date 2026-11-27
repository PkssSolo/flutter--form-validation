import 'package:ejari/features/home/domain/entities/unit.dart';

/// Hive-persisted representation of [Unit].
///
/// Serialized by `UnitModelAdapter` (typeId 1).
class UnitModel extends Unit {
  const UnitModel({
    required super.id,
    required super.propertyId,
    required super.name,
    super.standard = Unit.standardRegular,
    super.status = Unit.statusAvailable,
  });

  factory UnitModel.fromEntity(Unit entity) {
    if (entity is UnitModel) return entity;
    return UnitModel(
      id: entity.id,
      propertyId: entity.propertyId,
      name: entity.name,
      standard: entity.standard,
      status: entity.status,
    );
  }

  Unit toEntity() => Unit(
        id: id,
        propertyId: propertyId,
        name: name,
        standard: standard,
        status: status,
      );

  factory UnitModel.fromMap(Map<String, dynamic> map) {
    return UnitModel(
      id: map['id'] as String,
      propertyId: map['propertyId'] as String,
      name: map['name'] as String,
      standard: map['standard'] as String? ?? Unit.standardRegular,
      status: map['status'] as String? ?? Unit.statusAvailable,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'propertyId': propertyId,
      'name': name,
      'standard': standard,
      'status': status,
    };
  }
}
