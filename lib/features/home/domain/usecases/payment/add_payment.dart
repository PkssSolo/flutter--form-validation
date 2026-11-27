import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Records a new payment, ensuring `remainingBalance` is computed from
/// `totalAmountDue - amountPaid` to support full, partial, and advance
/// payments consistently.
class AddPayment {
  const AddPayment(this._repository);

  final PaymentRepository _repository;

  Future<void> call(Payment payment) =>
      _repository.add(payment.withCalculatedBalance());
}
