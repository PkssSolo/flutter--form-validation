import 'package:ejari/features/home/domain/usecases/service/add_service.dart';
import 'package:ejari/features/home/domain/usecases/service/delete_service.dart';
import 'package:ejari/features/home/domain/usecases/service/get_services.dart';
import 'package:ejari/features/home/domain/usecases/service/update_service.dart';
import 'package:ejari/features/home/domain/usecases/unit/add_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/delete_unit.dart';
import 'package:ejari/features/home/domain/usecases/unit/get_units.dart';
import 'package:ejari/features/home/domain/usecases/unit/update_unit.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:get/get.dart';

/// Ensures unit and service controllers are available on the Units route
/// without replacing live instances owned by `HomeBinding`.
class UnitsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<UnitsController>()) {
      Get.lazyPut<UnitsController>(
        () => UnitsController(
          Get.find<GetUnits>(),
          Get.find<AddUnit>(),
          Get.find<UpdateUnit>(),
          Get.find<DeleteUnit>(),
        ),
      );
    }
    if (!Get.isRegistered<ServicesController>()) {
      Get.lazyPut<ServicesController>(
        () => ServicesController(
          Get.find<GetServices>(),
          Get.find<AddService>(),
          Get.find<UpdateService>(),
          Get.find<DeleteService>(),
        ),
      );
    }
  }
}
