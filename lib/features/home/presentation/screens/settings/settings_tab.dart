import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/utils/locale_service.dart';
import 'package:ejari/features/home/presentation/controllers/settings_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Settings Tab: Dark/Light theme, Arabic/English language, and PIN security.
class SettingsTab extends GetView<SettingsController> {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(top: 8, bottom: 32),
        children: [
          _SectionTitle(title: 'appearance'.tr),
          Card(
            child: Obx(
              () => SwitchListTile(
                secondary: Icon(
                  controller.isDarkMode.value
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
                title: Text('dark_mode'.tr),
                value: controller.isDarkMode.value,
                onChanged: controller.setDarkMode,
              ),
            ),
          ),
          _SectionTitle(title: 'language'.tr),
          Card(
            child: Obx(
              () => Column(
                children: [
                  RadioListTile<String>(
                    value: LocaleService.arabicCode,
                    groupValue: controller.languageCode.value,
                    title: Text('arabic'.tr),
                    onChanged: (String? value) {
                      if (value != null) controller.changeLanguage(value);
                    },
                  ),
                  const Divider(),
                  RadioListTile<String>(
                    value: LocaleService.englishCode,
                    groupValue: controller.languageCode.value,
                    title: Text('english'.tr),
                    onChanged: (String? value) {
                      if (value != null) controller.changeLanguage(value);
                    },
                  ),
                ],
              ),
            ),
          ),
          _SectionTitle(title: 'security'.tr),
          Card(
            child: Obx(
              () => Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.pin_outlined),
                    title: Text(
                      controller.hasPin.value
                          ? 'change_pin'.tr
                          : 'set_pin'.tr,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: controller.openChangePin,
                  ),
                  if (controller.hasPin.value) ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(
                        Icons.lock_open_rounded,
                        color: AppColors.error,
                      ),
                      title: Text(
                        'remove_pin'.tr,
                        style: const TextStyle(color: AppColors.error),
                      ),
                      onTap: () async {
                        final bool confirmed = await showConfirmDeleteDialog(
                          context: context,
                          titleKey: 'remove_pin',
                          messageKey: 'remove_pin_confirm',
                          confirmLabelKey: 'confirm',
                        );
                        if (confirmed) {
                          await controller.removePin();
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          _SectionTitle(title: 'about'.tr),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.home_work_rounded,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'app_name'.tr,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'offline_mode'.tr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${'version'.tr} ${SettingsController.appVersion}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 6),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
