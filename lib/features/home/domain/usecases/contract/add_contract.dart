import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/usecases/unit/sync_unit_occupancy.dart';

/// Adds a new contract and synchronizes the linked unit and property occupancy
/// status.
class AddContract {
  const AddContract(this._repository, this._syncUnitOccupancy);

  final ContractRepository _repository;
  final SyncUnitOccupancy _syncUnitOccupancy;

  Future<void> call(Contract contract) async {
    await _repository.add(contract);
    await _syncUnitOccupancy(contract.unitId);
  }
}
