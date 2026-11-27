import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/pin/presentation/controllers/pin_mode.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:get/get.dart';

/// Shows the splash for a short moment, then routes to the PIN screen:
/// `verify` when a PIN exists, otherwise `create`.
class SplashController extends GetxController {
  SplashController(this._hiveService);

  final HiveService _hiveService;

  static const Duration _splashDuration = Duration(seconds: 2);

  @override
  void onReady() {
    super.onReady();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future<void>.delayed(_splashDuration);
    if (isClosed) return;

    if (!_hiveService.hasPin && _hiveService.isPinDisabled) {
      Get.offAllNamed<void>(AppRoutes.home);
      return;
    }

    final PinMode mode =
        _hiveService.hasPin ? PinMode.verify : PinMode.create;
    Get.offAllNamed<void>(AppRoutes.pin, arguments: mode);
  }
}
