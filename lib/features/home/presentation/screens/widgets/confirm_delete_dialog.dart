import 'package:ejari/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays a localized confirmation dialog before any delete action.
///
/// Returns `true` if the user confirmed deletion, otherwise `false`.
Future<bool> showConfirmDeleteDialog({
  required BuildContext context,
  required String messageKey,
  String titleKey = 'confirm_delete',
  String confirmLabelKey = 'delete',
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(titleKey.tr),
        content: Text(messageKey.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onStatus,
              minimumSize: const Size(0, 42),
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            ),
            child: Text(confirmLabelKey.tr),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
