import 'package:ejari/features/home/domain/usecases/service/add_service.dart';
import 'package:ejari/features/home/domain/usecases/service/delete_service.dart';
import 'package:ejari/features/home/domain/usecases/service/get_services.dart';
import 'package:ejari/features/home/domain/usecases/service/update_service.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:get/get.dart';

/// Ensures `ServicesController` is available on the Services route without
/// replacing the live instance owned by `HomeBinding`.
class ServicesBinding extends Bindings {
  @override
  void dependencies() {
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
