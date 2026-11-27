import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/usecases/property/add_property.dart';
import 'package:ejari/features/home/domain/usecases/property/delete_property.dart';
import 'package:ejari/features/home/domain/usecases/property/get_properties.dart';
import 'package:ejari/features/home/domain/usecases/property/update_property.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:get/get.dart';

/// Manages [Property] list state, search/filtering, and CRUD actions.
class PropertiesController extends GetxController {
  PropertiesController(
    this._getProperties,
    this._addProperty,
    this._updateProperty,
    this._deleteProperty,
  );

  final GetProperties _getProperties;
  final AddProperty _addProperty;
  final UpdateProperty _updateProperty;
  final DeleteProperty _deleteProperty;

  static const String filterAll = 'all';

  final RxList<Property> properties = <Property>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString typeFilter = filterAll.obs;
  final RxString statusFilter = filterAll.obs;

  @override
  void onInit() {
    super.onInit();
    loadProperties();
  }

  List<Property> get filteredProperties {
    final String query = searchQuery.value.trim().toLowerCase();
    final String type = typeFilter.value;
    final String status = statusFilter.value;

    return properties.where((Property property) {
      if (type != filterAll && property.type != type) return false;
      if (status != filterAll && property.status != status) return false;
      if (query.isEmpty) return true;
      return property.name.toLowerCase().contains(query) ||
          property.zoneId.toLowerCase().contains(query) ||
          (property.description?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Property? findById(String id) {
    for (final Property property in properties) {
      if (property.id == id) return property;
    }
    return null;
  }

  Future<void> loadProperties() async {
    isLoading.value = true;
    try {
      properties.assignAll(await _getProperties());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addProperty({
    required String name,
    required String type,
    String? description,
    required String status,
    required String zoneId,
  }) async {
    try {
      final String? cleanedDescription =
          description != null && description.trim().isNotEmpty
              ? description.trim()
              : null;
      final Property property = Property(
        id: IdGenerator.generate(),
        name: name.trim(),
        type: type,
        description: cleanedDescription,
        status: status,
        zoneId: zoneId.trim(),
        createdAt: DateTime.now(),
      );
      await _addProperty(property);
      await loadProperties();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updateProperty(Property property) async {
    try {
      await _updateProperty(property);
      await loadProperties();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deleteProperty(String id) async {
    try {
      await _deleteProperty(id);
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshAll();
      } else {
        await loadProperties();
      }
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }
}
