import 'package:ejari/features/home/domain/entities/contract.dart';

/// Hive-persisted representation of [Contract].
///
/// Serialized by `ContractModelAdapter` (typeId 4).
class ContractModel extends Contract {
  const ContractModel({
    required super.id,
    required super.tenantId,
    required super.unitId,
    required super.createdAt,
    required super.startDate,
    required super.endDate,
    required super.rentAmount,
    required super.insuranceAmount,
    super.witnesses = '',
    super.specialConditions = '',
    required super.dueDate,
  });

  factory ContractModel.fromEntity(Contract entity) {
    if (entity is ContractModel) return entity;
    return ContractModel(
      id: entity.id,
      tenantId: entity.tenantId,
      unitId: entity.unitId,
      createdAt: entity.createdAt,
      startDate: entity.startDate,
      endDate: entity.endDate,
      rentAmount: entity.rentAmount,
      insuranceAmount: entity.insuranceAmount,
      witnesses: entity.witnesses,
      specialConditions: entity.specialConditions,
      dueDate: entity.dueDate,
    );
  }

  Contract toEntity() => Contract(
        id: id,
        tenantId: tenantId,
        unitId: unitId,
        createdAt: createdAt,
        startDate: startDate,
        endDate: endDate,
        rentAmount: rentAmount,
        insuranceAmount: insuranceAmount,
        witnesses: witnesses,
        specialConditions: specialConditions,
        dueDate: dueDate,
      );

  factory ContractModel.fromMap(Map<String, dynamic> map) {
    return ContractModel(
      id: map['id'] as String,
      tenantId: map['tenantId'] as String,
      unitId: map['unitId'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate'] as int),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['endDate'] as int),
      rentAmount: (map['rentAmount'] as num).toDouble(),
      insuranceAmount: (map['insuranceAmount'] as num? ?? 0).toDouble(),
      witnesses: map['witnesses'] as String? ?? '',
      specialConditions: map['specialConditions'] as String? ?? '',
      dueDate: (map['dueDate'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'tenantId': tenantId,
      'unitId': unitId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'rentAmount': rentAmount,
      'insuranceAmount': insuranceAmount,
      'witnesses': witnesses,
      'specialConditions': specialConditions,
      'dueDate': dueDate,
    };
  }
}
