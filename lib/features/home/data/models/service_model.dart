import 'package:ejari/features/home/domain/entities/service.dart';

/// Hive-persisted representation of [Service].
///
/// Serialized by `ServiceModelAdapter` (typeId 3).
class ServiceModel extends Service {
  const ServiceModel({
    required super.id,
    required super.unitId,
    required super.name,
    required super.calculationType,
    required super.isIncludedInRent,
  });

  factory ServiceModel.fromEntity(Service entity) {
    if (entity is ServiceModel) return entity;
    return ServiceModel(
      id: entity.id,
      unitId: entity.unitId,
      name: entity.name,
      calculationType: entity.calculationType,
      isIncludedInRent: entity.isIncludedInRent,
    );
  }

  Service toEntity() => Service(
        id: id,
        unitId: unitId,
        name: name,
        calculationType: calculationType,
        isIncludedInRent: isIncludedInRent,
      );

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] as String,
      unitId: map['unitId'] as String,
      name: map['name'] as String,
      calculationType:
          map['calculationType'] as String? ?? Service.calculationFixed,
      isIncludedInRent: map['isIncludedInRent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'unitId': unitId,
      'name': name,
      'calculationType': calculationType,
      'isIncludedInRent': isIncludedInRent,
    };
  }
}
