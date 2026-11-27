import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';

/// Returns all properties, newest first.
class GetProperties {
  const GetProperties(this._repository);

  final PropertyRepository _repository;

  Future<List<Property>> call() => _repository.getAll();
}
