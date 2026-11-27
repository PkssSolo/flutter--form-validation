import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/screens/tenants/tenant_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Tenants Tab: landlord's offline directory of tenants (Add/Edit/Delete).
class TenantsTab extends GetView<TenantsController> {
  const TenantsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ContractsController contractsController =
        Get.find<ContractsController>();

    return Scaffold(
      appBar: AppBar(title: Text('tenants'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_tenants',
        onPressed: () => showTenantFormSheet(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text('add_tenant'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            child: TextField(
              onChanged: (String value) => controller.searchQuery.value = value,
              decoration: InputDecoration(
                hintText: 'search'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.tenants.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.tenants.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.people_outline_rounded,
                  title: 'no_tenants'.tr,
                  subtitle: 'no_tenants_hint'.tr,
                  actionLabel: 'add_tenant'.tr,
                  onAction: () => showTenantFormSheet(context),
                );
              }
              final List<Tenant> items = controller.filteredTenants;
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'no_results'.tr,
                );
              }
              // Track contracts reactively for badge count.
              contractsController.contracts.length;

              return ListView.builder(
                padding: const EdgeInsetsDirectional.only(top: 4, bottom: 96),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final Tenant tenant = items[index];
                  final int contractCount =
                      contractsController.contractCountForTenant(tenant.id);

                  return _TenantCard(
                    tenant: tenant,
                    contractCount: contractCount,
                    onEdit: () => showTenantFormSheet(context, tenant: tenant),
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_tenant_confirm',
                      );
                      if (confirmed) {
                        await controller.deleteTenant(tenant.id);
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

class _TenantCard extends StatelessWidget {
  const _TenantCard({
    required this.tenant,
    required this.contractCount,
    required this.onEdit,
    required this.onDelete,
  });

  final Tenant tenant;
  final int contractCount;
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
                CircleAvatar(
                  radius: 22,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.primary,
                  child: Text(
                    tenant.name.isNotEmpty
                        ? tenant.name.characters.first.toUpperCase()
                        : '?',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tenant.phone}  •  ${tenant.job}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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
                  label: 'family_members_label'.trParams(<String, String>{
                    'count': '${tenant.familyCount}',
                  }),
                  color: scheme.primary,
                  icon: Icons.groups_outlined,
                ),
                StatusBadge(
                  label: 'contracts_count_label'.trParams(<String, String>{
                    'count': '$contractCount',
                  }),
                  color: AppColors.info,
                  icon: Icons.description_outlined,
                ),
              ],
            ),
            if (tenant.hasGuarantees) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tenant.guarantees,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
