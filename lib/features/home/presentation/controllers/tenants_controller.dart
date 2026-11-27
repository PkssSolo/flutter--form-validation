import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/usecases/tenant/add_tenant.dart';
import 'package:ejari/features/home/domain/usecases/tenant/delete_tenant.dart';
import 'package:ejari/features/home/domain/usecases/tenant/get_tenants.dart';
import 'package:ejari/features/home/domain/usecases/tenant/update_tenant.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:get/get.dart';

/// Manages [Tenant] directory state, search, and CRUD actions.
class TenantsController extends GetxController {
  TenantsController(
    this._getTenants,
    this._addTenant,
    this._updateTenant,
    this._deleteTenant,
  );

  final GetTenants _getTenants;
  final AddTenant _addTenant;
  final UpdateTenant _updateTenant;
  final DeleteTenant _deleteTenant;

  final RxList<Tenant> tenants = <Tenant>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadTenants();
  }

  List<Tenant> get filteredTenants {
    final String query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return tenants.toList();
    return tenants.where((Tenant tenant) {
      return tenant.name.toLowerCase().contains(query) ||
          tenant.phone.toLowerCase().contains(query) ||
          tenant.job.toLowerCase().contains(query);
    }).toList();
  }

  Tenant? findById(String id) {
    for (final Tenant tenant in tenants) {
      if (tenant.id == id) return tenant;
    }
    return null;
  }

  Future<void> loadTenants() async {
    isLoading.value = true;
    try {
      tenants.assignAll(await _getTenants());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addTenant({
    required String name,
    required String phone,
    required int familyCount,
    required String job,
    required String guarantees,
  }) async {
    try {
      final Tenant tenant = Tenant(
        id: IdGenerator.generate(),
        name: name.trim(),
        phone: phone.trim(),
        familyCount: familyCount,
        job: job.trim(),
        guarantees: guarantees.trim(),
      );
      await _addTenant(tenant);
      await loadTenants();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updateTenant(Tenant tenant) async {
    try {
      await _updateTenant(tenant);
      await loadTenants();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deleteTenant(String id) async {
    try {
      await _deleteTenant(id);
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().refreshAll();
      } else {
        await loadTenants();
      }
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }
}
