import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';

/// Synchronizes a [Property]'s occupancy `status` from its [Unit]s.
///
/// A property is marked `rented` when it has at least one unit and all of its
/// units are `rented`; otherwise it is marked `available`.
class SyncPropertyOccupancy {
  const SyncPropertyOccupancy(
    this._propertyRepository,
    this._unitRepository,
  );

  final PropertyRepository _propertyRepository;
  final UnitRepository _unitRepository;

  Future<void> call(String propertyId) async {
    final Property? property = await _propertyRepository.getById(propertyId);
    if (property == null) return;

    final List<Unit> units = await _unitRepository.getByPropertyId(propertyId);
    final String expectedStatus = units.isNotEmpty &&
            units.every((Unit unit) => unit.isRented)
        ? Property.statusRented
        : Property.statusAvailable;

    if (property.status != expectedStatus) {
      await _propertyRepository.update(
        property.copyWith(status: expectedStatus),
      );
    }
  }
}
