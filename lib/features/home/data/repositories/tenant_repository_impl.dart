import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/tenant_model.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/repositories/tenant_repository.dart';

/// Hive-backed implementation of [TenantRepository].
class TenantRepositoryImpl implements TenantRepository {
  TenantRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.tenantsBox;

  @override
  Future<List<Tenant>> getAll() async {
    final List<Tenant> tenants = _hiveService
        .getAll<TenantModel>(_box)
        .map((TenantModel model) => model.toEntity())
        .toList();
    tenants.sort(
      (Tenant a, Tenant b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return tenants;
  }

  @override
  Future<Tenant?> getById(String id) async =>
      _hiveService.getById<TenantModel>(_box, id)?.toEntity();

  @override
  Future<void> add(Tenant tenant) => _save(tenant);

  @override
  Future<void> update(Tenant tenant) => _save(tenant);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  Future<void> _save(Tenant tenant) => _hiveService.put(
        _box,
        tenant.id,
        TenantModel.fromEntity(tenant),
      );
}
