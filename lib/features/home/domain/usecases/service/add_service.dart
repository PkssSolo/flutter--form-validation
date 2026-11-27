import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Adds a new service to a unit.
class AddService {
  const AddService(this._repository);

  final ServiceRepository _repository;

  Future<void> call(Service service) => _repository.add(service);
}
