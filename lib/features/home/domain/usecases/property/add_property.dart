import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';

/// Adds a new property.
class AddProperty {
  const AddProperty(this._repository);

  final PropertyRepository _repository;

  Future<void> call(Property property) => _repository.add(property);
}
