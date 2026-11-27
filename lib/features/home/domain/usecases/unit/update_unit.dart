import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';
import 'package:ejari/features/home/domain/usecases/property/sync_property_occupancy.dart';

/// Updates an existing unit and synchronizes affected parent properties.
class UpdateUnit {
  const UpdateUnit(this._repository, this._syncPropertyOccupancy);

  final UnitRepository _repository;
  final SyncPropertyOccupancy _syncPropertyOccupancy;

  Future<void> call(Unit unit) async {
    final Unit? previous = await _repository.getById(unit.id);
    await _repository.update(unit);
    await _syncPropertyOccupancy(unit.propertyId);
    if (previous != null && previous.propertyId != unit.propertyId) {
      await _syncPropertyOccupancy(previous.propertyId);
    }
  }
}
