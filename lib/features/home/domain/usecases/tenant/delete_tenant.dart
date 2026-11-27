import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';
import 'package:ejari/features/home/domain/usecases/unit/sync_unit_occupancy.dart';

/// Deletes a tenant together with all of their contracts and payments, then
/// synchronizes the occupancy status of every affected unit and property.
///
/// The UI must confirm with the user before invoking this use case.
class DeleteTenant {
  const DeleteTenant(
    this._tenantRepository,
    this._contractRepository,
    this._paymentRepository,
    this._syncUnitOccupancy,
  );

  final TenantRepository _tenantRepository;
  final ContractRepository _contractRepository;
  final PaymentRepository _paymentRepository;
  final SyncUnitOccupancy _syncUnitOccupancy;

  Future<void> call(String tenantId) async {
    final List<Contract> contracts =
        await _contractRepository.getByTenantId(tenantId);
    final List<String> contractIds =
        contracts.map((Contract c) => c.id).toList();
    final Set<String> affectedUnitIds =
        contracts.map((Contract c) => c.unitId).toSet();

    if (contractIds.isNotEmpty) {
      await _paymentRepository.deleteByContractIds(contractIds);
      await _contractRepository.deleteMany(contractIds);
    }

    await _tenantRepository.delete(tenantId);

    for (final String unitId in affectedUnitIds) {
      await _syncUnitOccupancy(unitId);
    }
  }
}
