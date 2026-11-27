import 'package:ejari/features/home/data/models/service_model.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [ServiceModel] (`typeId = 3`).
///
/// Field indices are append-only: never reorder or reuse them.
class ServiceModelAdapter extends TypeAdapter<ServiceModel> {
  static const int hiveTypeId = 3;

  @override
  int get typeId => hiveTypeId;

  @override
  ServiceModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ServiceModel(
      id: fields[0] as String,
      unitId: fields[1] as String,
      name: fields[2] as String,
      calculationType: fields[3] as String? ?? Service.calculationFixed,
      isIncludedInRent: fields[4] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, ServiceModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.unitId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.calculationType)
      ..writeByte(4)
      ..write(obj.isIncludedInRent);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceModelAdapter && other.typeId == typeId;
}
