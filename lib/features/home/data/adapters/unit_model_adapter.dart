import 'package:ejari/features/home/data/models/unit_model.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [UnitModel] (`typeId = 1`).
///
/// Field indices are append-only: never reorder or reuse them.
class UnitModelAdapter extends TypeAdapter<UnitModel> {
  static const int hiveTypeId = 1;

  @override
  int get typeId => hiveTypeId;

  @override
  UnitModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UnitModel(
      id: fields[0] as String,
      propertyId: fields[1] as String,
      name: fields[2] as String,
      standard: fields[3] as String? ?? Unit.standardRegular,
      status: fields[4] as String? ?? Unit.statusAvailable,
    );
  }

  @override
  void write(BinaryWriter writer, UnitModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.propertyId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.standard)
      ..writeByte(4)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnitModelAdapter && other.typeId == typeId;
}
