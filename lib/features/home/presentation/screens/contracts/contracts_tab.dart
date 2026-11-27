import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:ejari/features/home/presentation/screens/contracts/contract_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Contracts Tab: create, filter, edit, and delete lease contracts linking a
/// [Tenant] to a [Unit].
class ContractsTab extends GetView<ContractsController> {
  const ContractsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final TenantsController tenantsController = Get.find<TenantsController>();
    final UnitsController unitsController = Get.find<UnitsController>();
    final PropertiesController propertiesController =
        Get.find<PropertiesController>();

    return Scaffold(
      appBar: AppBar(title: Text('contracts'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_contracts',
        onPressed: () => showContractFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text('add_contract'.tr),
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
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  for (final MapEntry<String, String> entry in const [
                    MapEntry(ContractsController.filterAll, 'all'),
                    MapEntry(ContractsController.filterActive, 'active'),
                    MapEntry(ContractsController.filterUpcoming, 'upcoming'),
                    MapEntry(ContractsController.filterExpired, 'expired'),
                  ]) ...[
                    ChoiceChip(
                      label: Text(entry.value.tr),
                      selected: controller.statusFilter.value == entry.key,
                      onSelected: (_) =>
                          controller.statusFilter.value = entry.key,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              // Track related lists so resolved tenant/unit labels react live.
              tenantsController.tenants.length;
              unitsController.units.length;
              propertiesController.properties.length;

              if (controller.isLoading.value && controller.contracts.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.contracts.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.description_outlined,
                  title: 'no_contracts'.tr,
                  subtitle: 'no_contracts_hint'.tr,
                  actionLabel: 'add_contract'.tr,
                  onAction: () => showContractFormSheet(context),
                );
              }
              final List<Contract> items = controller.filteredContracts;
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'no_results'.tr,
                );
              }

              return ListView.builder(
                padding: const EdgeInsetsDirectional.only(top: 4, bottom: 96),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final Contract contract = items[index];
                  return _ContractCard(
                    contract: contract,
                    tenantName: controller.tenantNameFor(contract.tenantId),
                    unitLabel: controller.unitLabelFor(contract.unitId),
                    onEdit: () =>
                        showContractFormSheet(context, contract: contract),
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_contract_confirm',
                      );
                      if (confirmed) {
                        await controller.deleteContract(contract.id);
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

class _ContractCard extends StatelessWidget {
  const _ContractCard({
    required this.contract,
    required this.tenantName,
    required this.unitLabel,
    required this.onEdit,
    required this.onDelete,
  });

  final Contract contract;
  final String tenantName;
  final String unitLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final String statusKey;
    final Color statusColor;
    if (contract.isActive) {
      statusKey = 'active';
      statusColor = AppColors.success;
    } else if (contract.isUpcoming) {
      statusKey = 'upcoming';
      statusColor = AppColors.info;
    } else {
      statusKey = 'expired';
      statusColor = AppColors.error;
    }

    final int months = contract.durationInMonths;
    final String durationText = months > 0
        ? 'duration_months'.trParams(<String, String>{'count': '$months'})
        : 'duration_days'
            .trParams(<String, String>{'count': '${contract.durationInDays}'});

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenantName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        unitLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(label: statusKey.tr, color: statusColor),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoBlock(
                    label: 'rent_amount'.tr,
                    value: AppFormatters.money(contract.rentAmount),
                    valueColor: scheme.primary,
                  ),
                ),
                Expanded(
                  child: _InfoBlock(
                    label: 'insurance_amount'.tr,
                    value: AppFormatters.money(contract.insuranceAmount),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label:
                      '${AppFormatters.date(contract.startDate)} → ${AppFormatters.date(contract.endDate)} ($durationText)',
                  color: scheme.primary,
                  icon: Icons.date_range_rounded,
                ),
                StatusBadge(
                  label: 'pay_day_of_month'.trParams(<String, String>{
                    'day': '${contract.dueDate}',
                  }),
                  color: AppColors.info,
                  icon: Icons.event_repeat_rounded,
                ),
              ],
            ),
            if (contract.witnesses.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '${'witnesses'.tr}: ${contract.witnesses}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (contract.specialConditions.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${'special_conditions'.tr}: ${contract.specialConditions}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
