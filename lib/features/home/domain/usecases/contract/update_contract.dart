import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/usecases/unit/sync_unit_occupancy.dart';

/// Updates an existing contract and synchronizes occupancy status for the
/// current unit (and previous unit if the contract was moved).
class UpdateContract {
  const UpdateContract(this._repository, this._syncUnitOccupancy);

  final ContractRepository _repository;
  final SyncUnitOccupancy _syncUnitOccupancy;

  Future<void> call(Contract contract) async {
    final Contract? previous = await _repository.getById(contract.id);
    await _repository.update(contract);
    await _syncUnitOccupancy(contract.unitId);
    if (previous != null && previous.unitId != contract.unitId) {
      await _syncUnitOccupancy(previous.unitId);
    }
  }
}
