import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/screens/services/service_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays and manages all [Service]s attached to the [Unit] passed via
/// `Get.arguments`.
class ServicesScreen extends GetView<ServicesController> {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Object? args = Get.arguments;
    if (args is! Unit) {
      return Scaffold(
        appBar: AppBar(title: Text('services'.tr)),
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'unknown_unit'.tr,
        ),
      );
    }

    final Unit unit = args;

    return Scaffold(
      appBar: AppBar(title: Text('${unit.name} — ${'services'.tr}')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_services',
        onPressed: () => showServiceFormSheet(context, unitId: unit.id),
        icon: const Icon(Icons.add_rounded),
        label: Text('add_service'.tr),
      ),
      body: Column(
        children: [
          _UnitSummaryHeader(unit: unit),
          Expanded(
            child: Obx(() {
              final List<Service> items = controller.servicesForUnit(unit.id);
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.electrical_services_rounded,
                  title: 'no_services'.tr,
                  subtitle: 'no_services_hint'.tr,
                  actionLabel: 'add_service'.tr,
                  onAction: () =>
                      showServiceFormSheet(context, unitId: unit.id),
                );
              }

              return ListView.builder(
                padding: const EdgeInsetsDirectional.only(top: 4, bottom: 96),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final Service service = items[index];
                  return _ServiceCard(
                    service: service,
                    onEdit: () => showServiceFormSheet(
                      context,
                      unitId: unit.id,
                      service: service,
                    ),
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_service_confirm',
                      );
                      if (confirmed) {
                        await controller.deleteService(service.id);
                      }
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _UnitSummaryHeader extends StatelessWidget {
  const _UnitSummaryHeader({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color statusColor =
        unit.isRented ? AppColors.warning : AppColors.success;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Row(
          children: [
            Icon(
              unit.isVip
                  ? Icons.workspace_premium_rounded
                  : Icons.meeting_room_rounded,
              color: unit.isVip ? scheme.secondary : scheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'services'.tr,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    unit.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: AppOptions.unitStandardKey(unit.standard).tr,
              color: unit.isVip ? scheme.secondary : scheme.primary,
            ),
            const SizedBox(width: 6),
            StatusBadge(
              label: AppOptions.occupancyStatusKey(unit.status).tr,
              color: statusColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onDelete,
  });

  final Service service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    service.isMetered
                        ? Icons.speed_rounded
                        : Icons.receipt_long_rounded,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    service.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'edit'.tr,
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  tooltip: 'delete'.tr,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: AppOptions.serviceCalculationTypeKey(
                    service.calculationType,
                  ).tr,
                  color: service.isFixed ? scheme.primary : AppColors.info,
                  icon: service.isFixed
                      ? Icons.event_repeat_rounded
                      : Icons.speed_rounded,
                ),
                StatusBadge(
                  label: service.isIncludedInRent
                      ? 'included_in_rent'.tr
                      : 'separate_bill'.tr,
                  color: service.isIncludedInRent
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
