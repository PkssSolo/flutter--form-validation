import 'package:ejari/features/home/domain/entities/tenant.dart';

/// Persistence contract for [Tenant] entities.
abstract interface class TenantRepository {
  /// All tenants, sorted by name.
  Future<List<Tenant>> getAll();

  Future<Tenant?> getById(String id);

  Future<void> add(Tenant tenant);

  Future<void> update(Tenant tenant);

  Future<void> delete(String id);
}
