import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/payments_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:get/get.dart';

/// Controls bottom-navigation tab selection and coordinates cross-tab reloads
/// after cascading mutations or occupancy status synchronization.
class HomeController extends GetxController {
  static const int dashboardTab = 0;
  static const int propertiesTab = 1;
  static const int tenantsTab = 2;
  static const int contractsTab = 3;
  static const int paymentsTab = 4;
  static const int settingsTab = 5;

  /// Active tab index in [HomeScreen].
  final RxInt currentIndex = dashboardTab.obs;

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }

  /// Reloads every registered entity controller in parallel.
  Future<void> refreshAll() async {
    final List<Future<void>> tasks = <Future<void>>[];
    if (Get.isRegistered<PropertiesController>()) {
      tasks.add(Get.find<PropertiesController>().loadProperties());
    }
    if (Get.isRegistered<UnitsController>()) {
      tasks.add(Get.find<UnitsController>().loadUnits());
    }
    if (Get.isRegistered<ServicesController>()) {
      tasks.add(Get.find<ServicesController>().loadServices());
    }
    if (Get.isRegistered<TenantsController>()) {
      tasks.add(Get.find<TenantsController>().loadTenants());
    }
    if (Get.isRegistered<ContractsController>()) {
      tasks.add(Get.find<ContractsController>().loadContracts());
    }
    if (Get.isRegistered<PaymentsController>()) {
      tasks.add(Get.find<PaymentsController>().loadPayments());
    }
    await Future.wait<void>(tasks);
  }
}
