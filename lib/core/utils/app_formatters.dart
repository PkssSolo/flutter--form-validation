import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Locale-aware display formatting and tolerant number parsing.
abstract final class AppFormatters {
  static String get _localeCode => Get.locale?.languageCode ?? 'ar';

  /// Medium date, e.g. `19 Nov 2026` / `١٩ نوفمبر ٢٠٢٦`.
  static String date(DateTime value) =>
      DateFormat.yMMMd(_localeCode).format(value);

  /// Amount with grouping, up to 2 decimals, and the currency label.
  static String money(double value) =>
      '${NumberFormat('#,##0.##', _localeCode).format(value)} ${'currency'.tr}';

  /// Number for editable text fields: no grouping, no trailing `.0`.
  static String plainNumber(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();

  /// Localized contract duration. Numeric values are treated as months.
  static String months(String duration) {
    final int? count = int.tryParse(duration);
    if (count == null) return duration;
    return 'duration_months'.trParams(<String, String>{'count': '$count'});
  }

  /// Converts Arabic-Indic / Persian digits and separators to ASCII.
  static String normalizeDigits(String input) {
    const String arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const String persian = '۰۱۲۳۴۵۶۷۸۹';
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.runes) {
      final String char = String.fromCharCode(rune);
      final int arabicIndex = arabicIndic.indexOf(char);
      final int persianIndex = persian.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (persianIndex >= 0) {
        buffer.write(persianIndex);
      } else if (char == '٫') {
        buffer.write('.');
      } else if (char == '٬' || char == ',') {
        continue;
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString().trim();
  }

  static double? parseDouble(String? input) =>
      input == null ? null : double.tryParse(normalizeDigits(input));

  static int? parseInt(String? input) =>
      input == null ? null : int.tryParse(normalizeDigits(input));
}
