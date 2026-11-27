import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/service_model.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/repositories/service_repository.dart';

/// Hive-backed implementation of [ServiceRepository].
class ServiceRepositoryImpl implements ServiceRepository {
  ServiceRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.servicesBox;

  @override
  Future<List<Service>> getAll() async {
    final List<Service> services = _hiveService
        .getAll<ServiceModel>(_box)
        .map((ServiceModel model) => model.toEntity())
        .toList();
    services.sort(
      (Service a, Service b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return services;
  }

  @override
  Future<Service?> getById(String id) async =>
      _hiveService.getById<ServiceModel>(_box, id)?.toEntity();

  @override
  Future<List<Service>> getByUnitId(String unitId) async {
    final List<Service> all = await getAll();
    return all.where((Service service) => service.unitId == unitId).toList();
  }

  @override
  Future<void> add(Service service) => _save(service);

  @override
  Future<void> update(Service service) => _save(service);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  @override
  Future<void> deleteByUnitIds(Iterable<String> unitIds) {
    final Set<String> targets = unitIds.toSet();
    if (targets.isEmpty) return Future<void>.value();
    final List<String> ids = _hiveService
        .getAll<ServiceModel>(_box)
        .where((ServiceModel s) => targets.contains(s.unitId))
        .map((ServiceModel s) => s.id)
        .toList();
    return _hiveService.deleteAll(_box, ids);
  }

  Future<void> _save(Service service) => _hiveService.put(
        _box,
        service.id,
        ServiceModel.fromEntity(service),
      );
}
