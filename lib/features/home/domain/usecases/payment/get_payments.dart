import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Returns all payments, most recent payment date first.
class GetPayments {
  const GetPayments(this._repository);

  final PaymentRepository _repository;

  Future<List<Payment>> call() => _repository.getAll();
}
