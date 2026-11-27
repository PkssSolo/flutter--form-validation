import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';

/// Returns all contracts linked to a specific tenant.
class GetContractsByTenant {
  const GetContractsByTenant(this._repository);

  final ContractRepository _repository;

  Future<List<Contract>> call(String tenantId) =>
      _repository.getByTenantId(tenantId);
}
