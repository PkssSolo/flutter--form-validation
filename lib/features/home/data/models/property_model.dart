import 'package:ejari/features/home/domain/entities/property.dart';

/// Hive-persisted representation of [Property].
///
/// Serialized by `PropertyModelAdapter` (typeId 0).
class PropertyModel extends Property {
  const PropertyModel({
    required super.id,
    required super.name,
    required super.type,
    super.description,
    super.status = Property.statusAvailable,
    required super.zoneId,
    required super.createdAt,
  });

  factory PropertyModel.fromEntity(Property entity) {
    if (entity is PropertyModel) return entity;
    return PropertyModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      description: entity.description,
      status: entity.status,
      zoneId: entity.zoneId,
      createdAt: entity.createdAt,
    );
  }

  Property toEntity() => Property(
        id: id,
        name: name,
        type: type,
        description: description,
        status: status,
        zoneId: zoneId,
        createdAt: createdAt,
      );

  factory PropertyModel.fromMap(Map<String, dynamic> map) {
    return PropertyModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String? ?? Property.typeResidential,
      description: map['description'] as String?,
      status: map['status'] as String? ?? Property.statusAvailable,
      zoneId: map['zoneId'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'status': status,
      'zoneId': zoneId,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
