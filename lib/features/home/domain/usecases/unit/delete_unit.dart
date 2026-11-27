import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/payment_repository.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';
import 'package:ejari/features/home/domain/usecases/property/sync_property_occupancy.dart';

/// Deletes a unit together with its services, contracts, and payments, then
/// synchronizes its parent property's occupancy status.
///
/// The UI must confirm with the user before invoking this use case.
class DeleteUnit {
  const DeleteUnit(
    this._unitRepository,
    this._serviceRepository,
    this._contractRepository,
    this._paymentRepository,
    this._syncPropertyOccupancy,
  );

  final UnitRepository _unitRepository;
  final ServiceRepository _serviceRepository;
  final ContractRepository _contractRepository;
  final PaymentRepository _paymentRepository;
  final SyncPropertyOccupancy _syncPropertyOccupancy;

  Future<void> call(String unitId) async {
    final Unit? existing = await _unitRepository.getById(unitId);

    await _serviceRepository.deleteByUnitIds(<String>[unitId]);

    final List<Contract> contracts =
        await _contractRepository.getByUnitId(unitId);
    final List<String> contractIds =
        contracts.map((Contract c) => c.id).toList();

    if (contractIds.isNotEmpty) {
      await _paymentRepository.deleteByContractIds(contractIds);
      await _contractRepository.deleteMany(contractIds);
    }

    await _unitRepository.delete(unitId);

    if (existing != null) {
      await _syncPropertyOccupancy(existing.propertyId);
    }
  }
}
