import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/unit_model.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/repositories/unit_repository.dart';

/// Hive-backed implementation of [UnitRepository].
class UnitRepositoryImpl implements UnitRepository {
  UnitRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.unitsBox;

  @override
  Future<List<Unit>> getAll() async {
    final List<Unit> units = _hiveService
        .getAll<UnitModel>(_box)
        .map((UnitModel model) => model.toEntity())
        .toList();
    units.sort(
      (Unit a, Unit b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return units;
  }

  @override
  Future<Unit?> getById(String id) async =>
      _hiveService.getById<UnitModel>(_box, id)?.toEntity();

  @override
  Future<List<Unit>> getByPropertyId(String propertyId) async {
    final List<Unit> all = await getAll();
    return all.where((Unit unit) => unit.propertyId == propertyId).toList();
  }

  @override
  Future<void> add(Unit unit) => _save(unit);

  @override
  Future<void> update(Unit unit) => _save(unit);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  @override
  Future<void> deleteMany(Iterable<String> ids) =>
      _hiveService.deleteAll(_box, ids);

  Future<void> _save(Unit unit) => _hiveService.put(
        _box,
        unit.id,
        UnitModel.fromEntity(unit),
      );
}
