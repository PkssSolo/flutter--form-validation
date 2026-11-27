import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';
import 'package:ejari/features/home/domain/usecases/property/sync_property_occupancy.dart';

/// Adds a new unit and synchronizes its parent property's occupancy status.
class AddUnit {
  const AddUnit(this._repository, this._syncPropertyOccupancy);

  final UnitRepository _repository;
  final SyncPropertyOccupancy _syncPropertyOccupancy;

  Future<void> call(Unit unit) async {
    await _repository.add(unit);
    await _syncPropertyOccupancy(unit.propertyId);
  }
}
