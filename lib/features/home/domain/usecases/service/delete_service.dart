import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Deletes a single unit service.
class DeleteService {
  const DeleteService(this._repository);

  final ServiceRepository _repository;

  Future<void> call(String serviceId) => _repository.delete(serviceId);
}
