import 'package:ejari/features/home/domain/entities/payment.dart';

/// Persistence contract for [Payment] entities.
abstract interface class PaymentRepository {
  /// All payments, most recent payment date first.
  Future<List<Payment>> getAll();

  Future<Payment?> getById(String id);

  /// Payments linked to the contract with [contractId].
  Future<List<Payment>> getByContractId(String contractId);

  Future<void> add(Payment payment);

  Future<void> update(Payment payment);

  Future<void> delete(String id);

  /// Deletes every payment linked to any of [contractIds].
  Future<void> deleteByContractIds(Iterable<String> contractIds);
}
