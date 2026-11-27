import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Updates an existing payment, recalculating `remainingBalance` from
/// `totalAmountDue - amountPaid`.
class UpdatePayment {
  const UpdatePayment(this._repository);

  final PaymentRepository _repository;

  Future<void> call(Payment payment) =>
      _repository.update(payment.withCalculatedBalance());
}
