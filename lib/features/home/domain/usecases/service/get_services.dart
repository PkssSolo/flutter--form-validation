import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Returns all services across all units, sorted by name.
class GetServices {
  const GetServices(this._repository);

  final ServiceRepository _repository;

  Future<List<Service>> call() => _repository.getAll();
}
