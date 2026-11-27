import 'package:ejari/features/home/domain/entities/service.dart';

/// Persistence contract for [Service] entities.
abstract interface class ServiceRepository {
  /// All services across all units, sorted by name.
  Future<List<Service>> getAll();

  Future<Service?> getById(String id);

  /// Services attached to the unit with [unitId].
  Future<List<Service>> getByUnitId(String unitId);

  Future<void> add(Service service);

  Future<void> update(Service service);

  Future<void> delete(String id);

  /// Deletes every service linked to any of [unitIds].
  Future<void> deleteByUnitIds(Iterable<String> unitIds);
}
