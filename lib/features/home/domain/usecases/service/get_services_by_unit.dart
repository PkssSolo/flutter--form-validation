import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Returns all services attached to a specific unit.
class GetServicesByUnit {
  const GetServicesByUnit(this._repository);

  final ServiceRepository _repository;

  Future<List<Service>> call(String unitId) => _repository.getByUnitId(unitId);
}
