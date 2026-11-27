import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/pin/presentation/controllers/pin_controller.dart';
import 'package:get/get.dart';

class PinBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PinController>(
      () => PinController(Get.find<HiveService>()),
    );
  }
}
