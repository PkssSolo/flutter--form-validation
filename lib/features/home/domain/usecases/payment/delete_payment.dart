import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Deletes a single payment.
class DeletePayment {
  const DeletePayment(this._repository);

  final PaymentRepository _repository;

  Future<void> call(String paymentId) => _repository.delete(paymentId);
}
