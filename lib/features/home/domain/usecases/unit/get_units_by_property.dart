import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';

/// Returns all units belonging to a specific property.
class GetUnitsByProperty {
  const GetUnitsByProperty(this._repository);

  final UnitRepository _repository;

  Future<List<Unit>> call(String propertyId) =>
      _repository.getByPropertyId(propertyId);
}
