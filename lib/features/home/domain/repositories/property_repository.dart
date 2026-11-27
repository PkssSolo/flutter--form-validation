import 'package:ejari/features/home/domain/entities/property.dart';

/// Persistence contract for [Property] entities.
abstract interface class PropertyRepository {
  /// All properties, newest first.
  Future<List<Property>> getAll();

  Future<Property?> getById(String id);

  Future<void> add(Property property);

  Future<void> update(Property property);

  Future<void> delete(String id);
}
