import 'package:ejari/features/home/data/models/property_model.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [PropertyModel] (`typeId = 0`).
///
/// Field indices are append-only: never reorder or reuse them.
class PropertyModelAdapter extends TypeAdapter<PropertyModel> {
  static const int hiveTypeId = 0;

  @override
  int get typeId => hiveTypeId;

  @override
  PropertyModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyModel(
      id: fields[0] as String,
      name: fields[1] as String,
      type: fields[2] as String? ?? Property.typeResidential,
      description: fields[3] as String?,
      status: fields[4] as String? ?? Property.statusAvailable,
      zoneId: fields[5] as String? ?? '',
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.zoneId)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyModelAdapter && other.typeId == typeId;
}
