import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/add_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/delete_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/get_units.dart';
import 'package:ejari/features/home/domain/usecases/unit/update_unit.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:get/get.dart';

/// Manages [Unit] state across all properties, filtering, and CRUD actions.
class UnitsController extends GetxController {
  UnitsController(
    this._getUnits,
    this._addUnit,
    this._updateUnit,
    this._deleteUnit,
  );

  final GetUnits _getUnits;
  final AddUnit _addUnit;
  final UpdateUnit _updateUnit;
  final DeleteUnit _deleteUnit;

  static const String filterAll = 'all';

  final RxList<Unit> units = <Unit>[].obs;
  final RxBool isLoading = false.obs;
  final RxString statusFilter = filterAll.obs;

  @override
  void onInit() {
    super.onInit();
    loadUnits();
  }

  List<Unit> unitsForProperty(String propertyId) =>
      units.where((Unit unit) => unit.propertyId == propertyId).toList();

  List<Unit> filteredUnitsForProperty(String propertyId) {
    final String status = statusFilter.value;
    return units.where((Unit unit) {
      if (unit.propertyId != propertyId) return false;
      if (status != filterAll && unit.status != status) return false;
      return true;
    }).toList();
  }

  int unitCountForProperty(String propertyId) =>
      units.where((Unit u) => u.propertyId == propertyId).length;

  int rentedUnitCountForProperty(String propertyId) => units
      .where((Unit u) => u.propertyId == propertyId && u.isRented)
      .length;

  List<Unit> get availableUnits =>
      units.where((Unit unit) => unit.isAvailable).toList();

  Unit? findById(String id) {
    for (final Unit unit in units) {
      if (unit.id == id) return unit;
    }
    return null;
  }

  Future<void> loadUnits() async {
    isLoading.value = true;
    try {
      units.assignAll(await _getUnits());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addUnit({
    required String propertyId,
    required String name,
    required String standard,
    required String status,
  }) async {
    try {
      final Unit unit = Unit(
        id: IdGenerator.generate(),
        propertyId: propertyId,
        name: name.trim(),
        standard: standard,
        status: status,
      );
      await _addUnit(unit);
      await _reloadUnitsAndProperties();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updateUnit(Unit unit) async {
    try {
      await _updateUnit(unit);
      await _reloadUnitsAndProperties();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deleteUnit(String id) async {
    try {
      await _deleteUnit(id);
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshAll();
      } else {
        await _reloadUnitsAndProperties();
      }
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }

  Future<void> _reloadUnitsAndProperties() async {
    await loadUnits();
    if (Get.isRegistered<PropertiesController>()) {
      await Get.find<PropertiesController>().loadProperties();
    }
  }
}
