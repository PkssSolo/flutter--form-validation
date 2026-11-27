import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';
import 'package:ejari/features/home/domain/usecases/unit/sync_unit_occupancy.dart';

/// Deletes a contract together with all of its payments, then synchronizes the
/// linked unit and property occupancy status.
///
/// The UI must confirm with the user before invoking this use case.
class DeleteContract {
  const DeleteContract(
    this._contractRepository,
    this._paymentRepository,
    this._syncUnitOccupancy,
  );

  final ContractRepository _contractRepository;
  final PaymentRepository _paymentRepository;
  final SyncUnitOccupancy _syncUnitOccupancy;

  Future<void> call(String contractId) async {
    final Contract? existing = await _contractRepository.getById(contractId);
    await _paymentRepository.deleteByContractIds(<String>[contractId]);
    await _contractRepository.delete(contractId);
    if (existing != null) {
      await _syncUnitOccupancy(existing.unitId);
    }
  }
}
