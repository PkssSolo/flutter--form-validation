import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/id_generator.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/usecases/service/add_service.dart';
import 'package:ejari/features/home/domain/usecases/service/delete_service.dart';
import 'package:ejari/features/home/domain/usecases/service/get_services.dart';
import 'package:ejari/features/home/domain/usecases/service/update_service.dart';
import 'package:get/get.dart';

/// Manages unit [Service] records (Water, Electricity, Security, etc.),
/// supporting fixed-monthly and metered billing options.
class ServicesController extends GetxController {
  ServicesController(
    this._getServices,
    this._addService,
    this._updateService,
    this._deleteService,
  );

  final GetServices _getServices;
  final AddService _addService;
  final UpdateService _updateService;
  final DeleteService _deleteService;

  final RxList<Service> services = <Service>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  List<Service> servicesForUnit(String unitId) =>
      services.where((Service s) => s.unitId == unitId).toList();

  int serviceCountForUnit(String unitId) =>
      services.where((Service s) => s.unitId == unitId).length;

  Future<void> loadServices() async {
    isLoading.value = true;
    try {
      services.assignAll(await _getServices());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addService({
    required String unitId,
    required String name,
    required String calculationType,
    required bool isIncludedInRent,
  }) async {
    try {
      final Service service = Service(
        id: IdGenerator.generate(),
        unitId: unitId,
        name: name.trim(),
        calculationType: calculationType,
        isIncludedInRent: isIncludedInRent,
      );
      await _addService(service);
      await loadServices();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<bool> updateService(Service service) async {
    try {
      await _updateService(service);
      await loadServices();
      AppSnackbar.success('saved_successfully');
      return true;
    } catch (_) {
      AppSnackbar.error('operation_failed');
      return false;
    }
  }

  Future<void> deleteService(String id) async {
    try {
      await _deleteService(id);
      await loadServices();
      AppSnackbar.success('deleted_successfully');
    } catch (_) {
      AppSnackbar.error('operation_failed');
    }
  }
}
