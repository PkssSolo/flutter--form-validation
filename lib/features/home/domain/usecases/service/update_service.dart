import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Updates an existing unit service.
class UpdateService {
  const UpdateService(this._repository);

  final ServiceRepository _repository;

  Future<void> call(Service service) => _repository.update(service);
}
