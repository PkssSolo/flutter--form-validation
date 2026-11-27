import 'package:ejari/features/home/domain/entities/unit.dart';

/// Persistence contract for [Unit] entities.
abstract interface class UnitRepository {
  /// All units, sorted by name.
  Future<List<Unit>> getAll();

  Future<Unit?> getById(String id);

  /// Units belonging to the property with [propertyId].
  Future<List<Unit>> getByPropertyId(String propertyId);

  Future<void> add(Unit unit);

  Future<void> update(Unit unit);

  Future<void> delete(String id);

  Future<void> deleteMany(Iterable<String> ids);
}
