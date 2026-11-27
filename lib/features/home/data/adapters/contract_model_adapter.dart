import 'package:ejari/features/home/data/models/contract_model.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [ContractModel] (`typeId = 4`).
///
/// Field indices are append-only: never reorder or reuse them.
class ContractModelAdapter extends TypeAdapter<ContractModel> {
  static const int hiveTypeId = 4;

  @override
  int get typeId => hiveTypeId;

  @override
  ContractModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContractModel(
      id: fields[0] as String,
      tenantId: fields[1] as String,
      unitId: fields[2] as String,
      createdAt: fields[3] as DateTime,
      startDate: fields[4] as DateTime,
      endDate: fields[5] as DateTime,
      rentAmount: (fields[6] as num).toDouble(),
      insuranceAmount: (fields[7] as num? ?? 0).toDouble(),
      witnesses: fields[8] as String? ?? '',
      specialConditions: fields[9] as String? ?? '',
      dueDate: (fields[10] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, ContractModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tenantId)
      ..writeByte(2)
      ..write(obj.unitId)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.endDate)
      ..writeByte(6)
      ..write(obj.rentAmount)
      ..writeByte(7)
      ..write(obj.insuranceAmount)
      ..writeByte(8)
      ..write(obj.witnesses)
      ..writeByte(9)
      ..write(obj.specialConditions)
      ..writeByte(10)
      ..write(obj.dueDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractModelAdapter && other.typeId == typeId;
}
