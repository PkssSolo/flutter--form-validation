import 'package:ejari/features/home/data/models/tenant_model.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [TenantModel] (`typeId = 2`).
///
/// Field indices are append-only: never reorder or reuse them.
class TenantModelAdapter extends TypeAdapter<TenantModel> {
  static const int hiveTypeId = 2;

  @override
  int get typeId => hiveTypeId;

  @override
  TenantModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TenantModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String? ?? '',
      familyCount: (fields[3] as num? ?? 0).toInt(),
      job: fields[4] as String? ?? '',
      guarantees: fields[5] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, TenantModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.familyCount)
      ..writeByte(4)
      ..write(obj.job)
      ..writeByte(5)
      ..write(obj.guarantees);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TenantModelAdapter && other.typeId == typeId;
}
