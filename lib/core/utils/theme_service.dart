import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'hive_service.dart';

/// Manages Light / Dark mode and persists the choice in Hive.
class ThemeService extends GetxService {
  ThemeService(this._hiveService);

  final HiveService _hiveService;

  /// Reactive dark-mode flag, initialized from the persisted preference.
  late final RxBool isDarkMode = _hiveService.getIsDarkMode().obs;

  /// Theme mode to pass to `GetMaterialApp.themeMode`.
  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  /// Applies and persists the requested mode.
  Future<void> setDarkMode(bool value) async {
    if (isDarkMode.value == value) return;
    isDarkMode.value = value;
    Get.changeThemeMode(themeMode);
    await _hiveService.saveIsDarkMode(value);
  }

  /// Switches between Light and Dark mode.
  Future<void> toggleTheme() => setDarkMode(!isDarkMode.value);
}
