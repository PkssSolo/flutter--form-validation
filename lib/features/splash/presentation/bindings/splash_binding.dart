import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/splash/presentation/controllers/splash_controller.dart';
import 'package:get/get.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // Created eagerly: the splash screen never reads the controller, but the
    // controller drives navigation from `onReady`.
    Get.put<SplashController>(SplashController(Get.find<HiveService>()));
  }
}
