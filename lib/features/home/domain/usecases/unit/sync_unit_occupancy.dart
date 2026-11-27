import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/contract_repository.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';
import 'package:ejari/features/home/domain/usecases/property/sync_property_occupancy.dart';

/// Synchronizes a [Unit]'s occupancy `status` from its contracts, then updates
/// its parent property's occupancy status.
class SyncUnitOccupancy {
  const SyncUnitOccupancy(
    this._unitRepository,
    this._contractRepository,
    this._syncPropertyOccupancy,
  );

  final UnitRepository _unitRepository;
  final ContractRepository _contractRepository;
  final SyncPropertyOccupancy _syncPropertyOccupancy;

  Future<void> call(String unitId) async {
    final Unit? unit = await _unitRepository.getById(unitId);
    if (unit == null) return;

    final List<Contract> contracts =
        await _contractRepository.getByUnitId(unitId);
    final bool isOccupied = contracts.any((Contract c) => c.occupiesUnit);
    final String expectedStatus =
        isOccupied ? Unit.statusRented : Unit.statusAvailable;

    if (unit.status != expectedStatus) {
      await _unitRepository.update(unit.copyWith(status: expectedStatus));
    }

    await _syncPropertyOccupancy(unit.propertyId);
  }
}
