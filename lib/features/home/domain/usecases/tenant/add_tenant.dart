import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';

/// Adds a new tenant record.
class AddTenant {
  const AddTenant(this._repository);

  final TenantRepository _repository;

  Future<void> call(Tenant tenant) => _repository.add(tenant);
}
