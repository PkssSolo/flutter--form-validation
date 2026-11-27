import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:ejari/features/home/presentation/screens/properties/property_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Properties Tab: list, filter, add/edit/delete properties, and tap any
/// property to drill down into its [UnitsScreen].
class PropertiesTab extends GetView<PropertiesController> {
  const PropertiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final UnitsController unitsController = Get.find<UnitsController>();

    return Scaffold(
      appBar: AppBar(title: Text('properties'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_properties',
        onPressed: () => showPropertyFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text('add_property'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
            child: TextField(
              onChanged: (String value) => controller.searchQuery.value = value,
              decoration: InputDecoration(
                hintText: 'search'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          _FilterRow(controller: controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.properties.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.properties.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.apartment_rounded,
                  title: 'no_properties'.tr,
                  subtitle: 'no_properties_hint'.tr,
                  actionLabel: 'add_property'.tr,
                  onAction: () => showPropertyFormSheet(context),
                );
              }
              final List<Property> items = controller.filteredProperties;
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'no_results'.tr,
                );
              }
              // Read unitsController.units.length so badges react to unit changes.
              unitsController.units.length;

              return ListView.builder(
                padding: const EdgeInsetsDirectional.only(top: 4, bottom: 96),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final Property property = items[index];
                  final int totalUnits =
                      unitsController.unitCountForProperty(property.id);
                  final int rentedUnits =
                      unitsController.rentedUnitCountForProperty(property.id);

                  return _PropertyCard(
                    property: property,
                    totalUnits: totalUnits,
                    rentedUnits: rentedUnits,
                    onTap: () {
                      unitsController.statusFilter.value =
                          UnitsController.filterAll;
                      Get.toNamed<void>(
                        AppRoutes.units,
                        arguments: property,
                      );
                    },
                    onEdit: () => showPropertyFormSheet(
                      context,
                      property: property,
                    ),
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_property_confirm',
                      );
                      if (confirmed) {
                        await controller.deleteProperty(property.id);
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

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.controller});

  final PropertiesController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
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
              selected: controller.typeFilter.value ==
                      PropertiesController.filterAll &&
                  controller.statusFilter.value ==
                      PropertiesController.filterAll,
              onSelected: (_) {
                controller.typeFilter.value = PropertiesController.filterAll;
                controller.statusFilter.value = PropertiesController.filterAll;
              },
            ),
            const SizedBox(width: 8),
            for (final String type in AppOptions.propertyTypes) ...[
              ChoiceChip(
                label: Text(AppOptions.propertyTypeKey(type).tr),
                selected: controller.typeFilter.value == type,
                onSelected: (bool selected) {
                  controller.typeFilter.value =
                      selected ? type : PropertiesController.filterAll;
                },
              ),
              const SizedBox(width: 8),
            ],
            for (final String status in AppOptions.occupancyStatuses) ...[
              ChoiceChip(
                label: Text(AppOptions.occupancyStatusKey(status).tr),
                selected: controller.statusFilter.value == status,
                onSelected: (bool selected) {
                  controller.statusFilter.value =
                      selected ? status : PropertiesController.filterAll;
                },
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({
    required this.property,
    required this.totalUnits,
    required this.rentedUnits,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Property property;
  final int totalUnits;
  final int rentedUnits;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color statusColor =
        property.isRented ? AppColors.warning : AppColors.success;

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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      property.isCommercial
                          ? Icons.storefront_rounded
                          : Icons.home_work_rounded,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                property.zoneId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (String value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 8),
                            Text('edit'.tr),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'delete'.tr,
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (property.description != null &&
                  property.description!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  property.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: AppOptions.propertyTypeKey(property.type).tr,
                    color: scheme.primary,
                  ),
                  StatusBadge(
                    label: AppOptions.occupancyStatusKey(property.status).tr,
                    color: statusColor,
                  ),
                  StatusBadge(
                    label: 'units_ratio'.trParams(<String, String>{
                      'occupied': '$rentedUnits',
                      'total': '$totalUnits',
                    }),
                    color: AppColors.info,
                    icon: Icons.meeting_room_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'tap_to_manage_units'.tr,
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
