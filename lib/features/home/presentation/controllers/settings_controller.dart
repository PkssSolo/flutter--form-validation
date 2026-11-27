import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/core/utils/locale_service.dart';
import 'package:ejari/core/utils/theme_service.dart';
import 'package:ejari/features/pin/presentation/controllers/pin_mode.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:get/get.dart';

/// Manages the Settings tab: dark theme, app language, and PIN security.
class SettingsController extends GetxController {
  SettingsController(
    this._themeService,
    this._localeService,
    this._hiveService,
  );

  final ThemeService _themeService;
  final LocaleService _localeService;
  final HiveService _hiveService;

  static const String appVersion = '1.0.0';

  RxBool get isDarkMode => _themeService.isDarkMode;
  RxString get languageCode => _localeService.languageCode;
  late final RxBool hasPin = _hiveService.hasPin.obs;

  Future<void> setDarkMode(bool value) => _themeService.setDarkMode(value);

  Future<void> changeLanguage(String code) => _localeService.changeLocale(code);

  Future<void> openChangePin() async {
    await Get.toNamed<void>(AppRoutes.pin, arguments: PinMode.change);
    hasPin.value = _hiveService.hasPin;
  }

  Future<void> removePin() async {
    await _hiveService.deletePin();
    hasPin.value = false;
    AppSnackbar.success('pin_removed');
  }
}
