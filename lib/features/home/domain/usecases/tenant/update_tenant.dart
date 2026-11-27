import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';

/// Updates an existing tenant record.
class UpdateTenant {
  const UpdateTenant(this._repository);

  final TenantRepository _repository;

  Future<void> call(Tenant tenant) => _repository.update(tenant);
}
