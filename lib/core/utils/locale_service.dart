import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'hive_service.dart';

/// Manages the app language (Arabic RTL / English LTR) and persists it in Hive.
class LocaleService extends GetxService {
  LocaleService(this._hiveService);

  final HiveService _hiveService;

  static const String arabicCode = 'ar';
  static const String englishCode = 'en';

  static const Locale arabic = Locale(arabicCode);
  static const Locale english = Locale(englishCode);

  /// Locales passed to `GetMaterialApp.supportedLocales`.
  static const List<Locale> supportedLocales = [arabic, english];

  /// Locale used when a translation key or locale is missing.
  static const Locale fallbackLocale = arabic;

  /// Reactive language code, initialized from the persisted preference.
  late final RxString languageCode = _normalize(_hiveService.getLocaleCode()).obs;

  /// Locale to pass to `GetMaterialApp.locale`.
  Locale get locale => Locale(languageCode.value);

  bool get isArabic => languageCode.value == arabicCode;

  /// Text direction for the active language.
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  /// Applies and persists [code] (`ar` or `en`). Unknown codes fall back to
  /// Arabic. Text direction follows automatically through the localization
  /// delegates of `GetMaterialApp`.
  Future<void> changeLocale(String code) async {
    final String normalized = _normalize(code);
    if (languageCode.value == normalized) return;
    languageCode.value = normalized;
    await Get.updateLocale(Locale(normalized));
    await _hiveService.saveLocaleCode(normalized);
  }

  /// Switches between Arabic and English.
  Future<void> toggleLocale() =>
      changeLocale(isArabic ? englishCode : arabicCode);

  String _normalize(String code) =>
      code == englishCode ? englishCode : arabicCode;
}
