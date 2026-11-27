import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:ejari/features/home/presentation/screens/units/unit_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays all [Unit]s belonging to the [Property] passed via `Get.arguments`.
///
/// Tapping any unit navigates to [ServicesScreen] to manage its services.
class UnitsScreen extends GetView<UnitsController> {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Object? args = Get.arguments;
    if (args is! Property) {
      return Scaffold(
        appBar: AppBar(title: Text('units'.tr)),
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'unknown_property'.tr,
        ),
      );
    }

    final Property property = args;
    final ServicesController servicesController =
        Get.find<ServicesController>();

    return Scaffold(
      appBar: AppBar(title: Text(property.name)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_units',
        onPressed: () =>
            showUnitFormSheet(context, propertyId: property.id),
        icon: const Icon(Icons.add_rounded),
        label: Text('add_unit'.tr),
      ),
      body: Column(
        children: [
          _PropertySummaryHeader(property: property),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('all'.tr),
                    selected: controller.statusFilter.value ==
                        UnitsController.filterAll,
                    onSelected: (_) =>
                        controller.statusFilter.value = UnitsController.filterAll,
                  ),
                  const SizedBox(width: 8),
                  for (final String status in AppOptions.occupancyStatuses) ...[
                    ChoiceChip(
                      label: Text(AppOptions.occupancyStatusKey(status).tr),
                      selected: controller.statusFilter.value == status,
                      onSelected: (bool selected) {
                        controller.statusFilter.value =
                            selected ? status : UnitsController.filterAll;
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final List<Unit> allForProperty =
                  controller.unitsForProperty(property.id);
              if (allForProperty.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.meeting_room_outlined,
                  title: 'no_units'.tr,
                  subtitle: 'no_units_hint'.tr,
                  actionLabel: 'add_unit'.tr,
                  onAction: () =>
                      showUnitFormSheet(context, propertyId: property.id),
                );
              }
              final List<Unit> items =
                  controller.filteredUnitsForProperty(property.id);
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'no_results'.tr,
                );
              }
              // Track services list reactively for badge counts.
              servicesController.services.length;

              return ListView.builder(
                padding: const EdgeInsetsDirectional.only(top: 4, bottom: 96),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final Unit unit = items[index];
                  final int serviceCount =
                      servicesController.serviceCountForUnit(unit.id);

                  return _UnitCard(
                    unit: unit,
                    serviceCount: serviceCount,
                    onTap: () => Get.toNamed<void>(
                      AppRoutes.services,
                      arguments: unit,
                    ),
                    onEdit: () => showUnitFormSheet(
                      context,
                      propertyId: property.id,
                      unit: unit,
                    ),
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_unit_confirm',
                      );
                      if (confirmed) {
                        await controller.deleteUnit(unit.id);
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

class _PropertySummaryHeader extends StatelessWidget {
  const _PropertySummaryHeader({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final PropertiesController? propertiesController =
        Get.isRegistered<PropertiesController>()
            ? Get.find<PropertiesController>()
            : null;

    if (propertiesController == null) {
      return _buildCard(theme, scheme, property);
    }

    return Obx(() {
      final Property live =
          propertiesController.findById(property.id) ?? property;
      return _buildCard(theme, scheme, live);
    });
  }

  Widget _buildCard(ThemeData theme, ColorScheme scheme, Property live) {
    final Color statusColor =
        live.isRented ? AppColors.warning : AppColors.success;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Row(
          children: [
            Icon(
              live.isCommercial
                  ? Icons.storefront_rounded
                  : Icons.home_work_rounded,
              color: scheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'units'.tr,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    live.zoneId,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: AppOptions.occupancyStatusKey(live.status).tr,
              color: statusColor,
            ),
            const SizedBox(width: 6),
            StatusBadge(
              label: AppOptions.propertyTypeKey(live.type).tr,
              color: scheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.unit,
    required this.serviceCount,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Unit unit;
  final int serviceCount;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color statusColor =
        unit.isRented ? AppColors.warning : AppColors.success;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      color: unit.isVip
                          ? scheme.secondaryContainer
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      unit.isVip
                          ? Icons.workspace_premium_rounded
                          : Icons.meeting_room_rounded,
                      color: unit.isVip ? scheme.secondary : scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      unit.name,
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
                    label: AppOptions.unitStandardKey(unit.standard).tr,
                    color: unit.isVip ? scheme.secondary : scheme.primary,
                    icon: unit.isVip ? Icons.star_rounded : null,
                  ),
                  StatusBadge(
                    label: AppOptions.occupancyStatusKey(unit.status).tr,
                    color: statusColor,
                  ),
                  StatusBadge(
                    label: 'services_count_label'.trParams(<String, String>{
                      'count': '$serviceCount',
                    }),
                    color: AppColors.info,
                    icon: Icons.electrical_services_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'tap_to_manage_services'.tr,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: scheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
