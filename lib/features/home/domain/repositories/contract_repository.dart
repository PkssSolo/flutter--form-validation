import 'package:ejari/features/home/domain/entities/contract.dart';

/// Persistence contract for [Contract] entities.
abstract interface class ContractRepository {
  /// All contracts, newest first.
  Future<List<Contract>> getAll();

  Future<Contract?> getById(String id);

  /// Contracts linked to the unit with [unitId].
  Future<List<Contract>> getByUnitId(String unitId);

  /// Contracts linked to any unit in [unitIds].
  Future<List<Contract>> getByUnitIds(Iterable<String> unitIds);

  /// Contracts linked to the tenant with [tenantId].
  Future<List<Contract>> getByTenantId(String tenantId);

  Future<void> add(Contract contract);

  Future<void> update(Contract contract);

  Future<void> delete(String id);

  Future<void> deleteMany(Iterable<String> ids);
}
