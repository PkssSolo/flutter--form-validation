import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';

/// Returns all payments linked to a specific contract, newest first.
class GetPaymentsByContract {
  const GetPaymentsByContract(this._repository);

  final PaymentRepository _repository;

  Future<List<Payment>> call(String contractId) =>
      _repository.getByContractId(contractId);
}
