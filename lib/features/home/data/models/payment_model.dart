import 'package:ejari/features/home/domain/entities/payment.dart';

/// Hive-persisted representation of [Payment].
///
/// Serialized by `PaymentModelAdapter` (typeId 5).
class PaymentModel extends Payment {
  const PaymentModel({
    required super.id,
    required super.contractId,
    required super.amountPaid,
    required super.totalAmountDue,
    required super.remainingBalance,
    required super.paymentDate,
    required super.paymentMethod,
    super.referenceNumber,
    required super.paymentType,
  });

  factory PaymentModel.fromEntity(Payment entity) {
    if (entity is PaymentModel) return entity;
    return PaymentModel(
      id: entity.id,
      contractId: entity.contractId,
      amountPaid: entity.amountPaid,
      totalAmountDue: entity.totalAmountDue,
      remainingBalance: entity.remainingBalance,
      paymentDate: entity.paymentDate,
      paymentMethod: entity.paymentMethod,
      referenceNumber: entity.referenceNumber,
      paymentType: entity.paymentType,
    );
  }

  Payment toEntity() => Payment(
        id: id,
        contractId: contractId,
        amountPaid: amountPaid,
        totalAmountDue: totalAmountDue,
        remainingBalance: remainingBalance,
        paymentDate: paymentDate,
        paymentMethod: paymentMethod,
        referenceNumber: referenceNumber,
        paymentType: paymentType,
      );

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    final double amountPaid = (map['amountPaid'] as num).toDouble();
    final double totalAmountDue =
        (map['totalAmountDue'] as num? ?? amountPaid).toDouble();
    final double remainingBalance = map['remainingBalance'] != null
        ? (map['remainingBalance'] as num).toDouble()
        : Payment.calculateRemainingBalance(
            totalAmountDue: totalAmountDue,
            amountPaid: amountPaid,
          );
    return PaymentModel(
      id: map['id'] as String,
      contractId: map['contractId'] as String,
      amountPaid: amountPaid,
      totalAmountDue: totalAmountDue,
      remainingBalance: remainingBalance,
      paymentDate:
          DateTime.fromMillisecondsSinceEpoch(map['paymentDate'] as int),
      paymentMethod: map['paymentMethod'] as String? ?? Payment.methodCash,
      referenceNumber: map['referenceNumber'] as String?,
      paymentType: map['paymentType'] as String? ?? Payment.typeRent,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'contractId': contractId,
      'amountPaid': amountPaid,
      'totalAmountDue': totalAmountDue,
      'remainingBalance': remainingBalance,
      'paymentDate': paymentDate.millisecondsSinceEpoch,
      'paymentMethod': paymentMethod,
      'referenceNumber': referenceNumber,
      'paymentType': paymentType,
    };
  }
}
