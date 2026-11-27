import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/domain/usecases/contract/add_contract.dart';
import 'package:ejari/features/home/domain/usecases/contract/delete_contract.dart';
import 'package:ejari/features/home/domain/usecases/contract/get_contracts.dart';
import 'package:ejari/features/home/domain/usecases/contract/update_contract.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:get/get.dart';

/// Manages [Contract] state, filtering, label resolution, and CRUD actions.
class ContractsController extends GetxController {
  ContractsController(
    this._getContracts,
    this._addContract,
    this._updateContract,
    this._deleteContract,
    this._tenantsController,
    this._unitsController,
    this._propertiesController,
  );

  final GetContracts _getContracts;
  final AddContract _addContract;
  final UpdateContract _updateContract;
  final DeleteContract _deleteContract;
  final TenantsController _tenantsController;
  final UnitsController _unitsController;
  final PropertiesController _propertiesController;

  static const String filterAll = 'all';
  static const String filterActive = 'active';
  static const String filterUpcoming = 'upcoming';
  static const String filterExpired = 'expired';

  final RxList<Contract> contracts = <Contract>[].obs;
  final RxBool isLoading = false.obs;
  final RxString statusFilter = filterAll.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadContracts();
  }

  List<Contract> get filteredContracts {
    final String status = statusFilter.value;
    final String query = searchQuery.value.trim().toLowerCase();

    return contracts.where((Contract contract) {
      if (status == filterActive && !contract.isActive) return false;
      if (status == filterUpcoming && !contract.isUpcoming) return false;
      if (status == filterExpired && !contract.isExpired) return false;
      if (query.isEmpty) return true;

      final String tenantName = tenantNameFor(contract.tenantId).toLowerCase();
      final String unitLabel = unitLabelFor(contract.unitId).toLowerCase();
      return tenantName.contains(query) || unitLabel.contains(query);
    }).toList();
  }

  Contract? findById(String id) {
    for (final Contract contract in contracts) {
      if (contract.id == id) return contract;
    }
    return null;
  }

  int contractCountForTenant(String tenantId) =>
      contracts.where((Contract c) => c.tenantId == tenantId).length;

  String tenantNameFor(String tenantId) {
    final Tenant? tenant = _tenantsController.findById(tenantId);
    return tenant?.name ?? 'unknown_tenant'.tr;
  }

  String unitLabelFor(String unitId) {
    final Unit? unit = _unitsController.findById(unitId);
    if (unit == null) return 'unknown_unit'.tr;
    final Property? property = _propertiesController.findById(unit.propertyId);
    if (property == null) return unit.name;
    return '${property.name} — ${unit.name}';
  }

  String contractDisplayLabel(Contract contract) =>
      '${tenantNameFor(contract.tenantId)} (${unitLabelFor(contract.unitId)})';

  Future<void> loadContracts() async {
    isLoading.value = true;
    try {
      contracts.assignAll(await _getContracts());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addContract({
    required String tenantId,
    required String unitId,
    required DateTime startDate,
    required DateTime endDate,
    required double rentAmount,
    required double insuranceAmount,
    required String witnesses,
    required String specialConditions,
    required int dueDate,
  }) async {
    try {
      final Contract contract = Contract(
        id: IdGenerator.generate(),
        tenantId: tenantId,
        unitId: unitId,
        createdAt: DateTime.now(),
        startDate: startDate,
        endDate: endDate,
        rentAmount: rentAmount,
        insuranceAmount: insuranceAmount,
        witnesses: witnesses.trim(),
        specialConditions: specialConditions.trim(),
        dueDate: dueDate,
      );
      await _addContract(contract);
      await _reloadAfterContractMutation();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updateContract(Contract contract) async {
    try {
      await _updateContract(contract);
      await _reloadAfterContractMutation();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deleteContract(String id) async {
    try {
      await _deleteContract(id);
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshAll();
      } else {
        await _reloadAfterContractMutation();
      }
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }

  Future<void> _reloadAfterContractMutation() async {
    await Future.wait<void>(<Future<void>>[
      loadContracts(),
      _unitsController.loadUnits(),
      _propertiesController.loadProperties(),
    ]);
  }
}
