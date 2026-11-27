import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';

/// Returns all tenants, sorted by name.
class GetTenants {
  const GetTenants(this._repository);

  final TenantRepository _repository;

  Future<List<Tenant>> call() => _repository.getAll();
}
