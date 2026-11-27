import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/home/data/models/property_model.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/repositories/property_repository.dart';

/// Hive-backed implementation of [PropertyRepository].
class PropertyRepositoryImpl implements PropertyRepository {
  PropertyRepositoryImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _box = HiveService.propertiesBox;

  @override
  Future<List<Property>> getAll() async {
    final List<Property> properties = _hiveService
        .getAll<PropertyModel>(_box)
        .map((PropertyModel model) => model.toEntity())
        .toList();
    properties.sort((Property a, Property b) => b.createdAt.compareTo(a.createdAt));
    return properties;
  }

  @override
  Future<Property?> getById(String id) async =>
      _hiveService.getById<PropertyModel>(_box, id)?.toEntity();

  @override
  Future<void> add(Property property) => _save(property);

  @override
  Future<void> update(Property property) => _save(property);

  @override
  Future<void> delete(String id) => _hiveService.delete(_box, id);

  Future<void> _save(Property property) => _hiveService.put(
        _box,
        property.id,
        PropertyModel.fromEntity(property),
      );
}
