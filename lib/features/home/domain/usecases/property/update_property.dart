import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';

/// Updates an existing property.
class UpdateProperty {
  const UpdateProperty(this._repository);

  final PropertyRepository _repository;

  Future<void> call(Property property) => _repository.update(property);
}
