import 'package:get/get.dart';

import 'app_formatters.dart';

/// Reusable form validators. Each returns a translated error or `null`.
abstract final class AppValidators {
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9]{7,15}$');

  static String? required(String? value) =>
      value == null || value.trim().isEmpty ? 'field_required'.tr : null;

  /// Amount strictly greater than zero.
  static String? positiveAmount(String? value) {
    final String? requiredError = required(value);
    if (requiredError != null) return requiredError;
    final double? amount = AppFormatters.parseDouble(value);
    if (amount == null) return 'invalid_number'.tr;
    if (amount <= 0) return 'invalid_amount'.tr;
    return null;
  }

  /// Amount greater than or equal to zero.
  static String? nonNegativeAmount(String? value) {
    final String? requiredError = required(value);
    if (requiredError != null) return requiredError;
    final double? amount = AppFormatters.parseDouble(value);
    if (amount == null || amount < 0) return 'invalid_number'.tr;
    return null;
  }

  /// Whole number greater than or equal to zero (e.g., tenant `familyCount`).
  static String? nonNegativeInt(String? value) {
    final String? requiredError = required(value);
    if (requiredError != null) return requiredError;
    final int? count = AppFormatters.parseInt(value);
    if (count == null || count < 0) return 'invalid_number'.tr;
    return null;
  }

  static String? phone(String? value) {
    final String? requiredError = required(value);
    if (requiredError != null) return requiredError;
    final String normalized =
        AppFormatters.normalizeDigits(value!).replaceAll(RegExp(r'[\s-]'), '');
    return _phonePattern.hasMatch(normalized) ? null : 'invalid_phone'.tr;
  }

  /// Day of month between 1 and 31 (contract `dueDate`).
  static String? dueDate(String? value) {
    final String? requiredError = required(value);
    if (requiredError != null) return requiredError;
    final int? day = AppFormatters.parseInt(value);
    if (day == null || day < 1 || day > 31) return 'invalid_pay_date'.tr;
    return null;
  }

  /// Alias of [dueDate] for day-of-month validation (1–31).
  static String? payDay(String? value) => dueDate(value);
}
