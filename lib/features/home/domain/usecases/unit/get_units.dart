import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';

/// Returns all units across all properties, sorted by name.
class GetUnits {
  const GetUnits(this._repository);

  final UnitRepository _repository;

  Future<List<Unit>> call() => _repository.getAll();
}
