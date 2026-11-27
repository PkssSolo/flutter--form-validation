import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';

/// Returns all contracts linked to a specific unit.
class GetContractsByUnit {
  const GetContractsByUnit(this._repository);

  final ContractRepository _repository;

  Future<List<Contract>> call(String unitId) =>
      _repository.getByUnitId(unitId);
}
