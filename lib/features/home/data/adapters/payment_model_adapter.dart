import 'package:ejari/features/home/data/models/payment_model.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:hive/hive.dart';

/// Hand-written Hive adapter for [PaymentModel] (`typeId = 5`).
///
/// Field indices are append-only: never reorder or reuse them.
class PaymentModelAdapter extends TypeAdapter<PaymentModel> {
  static const int hiveTypeId = 5;

  @override
  int get typeId => hiveTypeId;

  @override
  PaymentModel read(BinaryReader reader) {
    final int numOfFields = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final double amountPaid = (fields[2] as num).toDouble();
    final double totalAmountDue =
        (fields[3] as num? ?? amountPaid).toDouble();
    final double remainingBalance = fields[4] != null
        ? (fields[4] as num).toDouble()
        : Payment.calculateRemainingBalance(
            totalAmountDue: totalAmountDue,
            amountPaid: amountPaid,
          );
    return PaymentModel(
      id: fields[0] as String,
      contractId: fields[1] as String,
      amountPaid: amountPaid,
      totalAmountDue: totalAmountDue,
      remainingBalance: remainingBalance,
      paymentDate: fields[5] as DateTime,
      paymentMethod: fields[6] as String? ?? Payment.methodCash,
      referenceNumber: fields[7] as String?,
      paymentType: fields[8] as String? ?? Payment.typeRent,
    );
  }

  @override
  void write(BinaryWriter writer, PaymentModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.contractId)
      ..writeByte(2)
      ..write(obj.amountPaid)
      ..writeByte(3)
      ..write(obj.totalAmountDue)
      ..writeByte(4)
      ..write(obj.remainingBalance)
      ..writeByte(5)
      ..write(obj.paymentDate)
      ..writeByte(6)
      ..write(obj.paymentMethod)
      ..writeByte(7)
      ..write(obj.referenceNumber)
      ..writeByte(8)
      ..write(obj.paymentType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentModelAdapter && other.typeId == typeId;
}
