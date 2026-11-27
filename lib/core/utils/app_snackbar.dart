import 'package:ejari/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Consistent, translated snackbars.
abstract final class AppSnackbar {
  static void success(String messageKey) =>
      _show('success', messageKey, AppColors.success, Icons.check_circle);

  static void error(String messageKey) =>
      _show('error', messageKey, AppColors.error, Icons.error_outline);

  static void info(String messageKey) =>
      _show('notice', messageKey, AppColors.info, Icons.info_outline);

  static void _show(
    String titleKey,
    String messageKey,
    Color color,
    IconData icon,
  ) {
    Get.snackbar(
      titleKey.tr,
      messageKey.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: color,
      colorText: AppColors.onStatus,
      icon: Icon(icon, color: AppColors.onStatus),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }
}
