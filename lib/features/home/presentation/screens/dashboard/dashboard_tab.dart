import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/presentation/controllers/dashboard_controller.dart';
import 'package:ejari/features/home/presentation/controllers/home_controller.dart';
import 'package:ejari/features/home/presentation/screens/contracts/contract_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/payments/payment_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/properties/property_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/tenants/tenant_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Home Tab (Dashboard): shows Total Properties, Occupied Units, Pending
/// Payments, quick actions, outstanding partial payments, and recent activity.
class DashboardTab extends GetView<DashboardController> {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HomeController homeController = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(title: Text('app_name'.tr)),
      body: Obx(() {
        final int totalProperties = controller.totalProperties;
        final int totalUnits = controller.totalUnits;
        final int occupiedUnits = controller.occupiedUnits;
        final double occupancyRate = controller.occupancyRate;
        final double pendingBalance = controller.totalPendingPayments;
        final int pendingCount = controller.pendingPaymentsCount;
        final double totalCollected = controller.totalCollected;
        final int activeContracts = controller.activeContracts;
        final int totalTenants = controller.totalTenants;
        final List<Payment> partialPayments = controller.partialPayments;
        final List<Payment> recentPayments = controller.recentPayments;

        return RefreshIndicator(
          onRefresh: homeController.refreshAll,
          child: ListView(
            padding: const EdgeInsetsDirectional.only(top: 8, bottom: 32),
            children: [
              // Primary KPI Grid
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.apartment_rounded,
                            label: 'total_properties'.tr,
                            value: '$totalProperties',
                            color: scheme.primary,
                            onTap: () => homeController
                                .changeTab(HomeController.propertiesTab),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.meeting_room_rounded,
                            label: 'occupied_units'.tr,
                            value: '$occupiedUnits / $totalUnits',
                            color: AppColors.info,
                            onTap: () => homeController
                                .changeTab(HomeController.propertiesTab),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.pending_actions_rounded,
                            label: 'pending_payments'.tr,
                            value: AppFormatters.money(pendingBalance),
                            subtitle: 'pending_count'.trParams(<String, String>{
                              'count': '$pendingCount',
                            }),
                            color: AppColors.warning,
                            onTap: () => homeController
                                .changeTab(HomeController.paymentsTab),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.account_balance_wallet_rounded,
                            label: 'total_collected'.tr,
                            value: AppFormatters.money(totalCollected),
                            color: AppColors.success,
                            onTap: () => homeController
                                .changeTab(HomeController.paymentsTab),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.description_rounded,
                            label: 'active_contracts'.tr,
                            value: '$activeContracts',
                            color: scheme.secondary,
                            onTap: () => homeController
                                .changeTab(HomeController.contractsTab),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.people_alt_rounded,
                            label: 'total_tenants'.tr,
                            value: '$totalTenants',
                            color: scheme.primary,
                            onTap: () => homeController
                                .changeTab(HomeController.tenantsTab),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Occupancy Progress Card
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'occupancy_rate'.tr,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(occupancyRate * 100).round()}%',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: occupancyRate,
                          minHeight: 10,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'units_ratio'.trParams(<String, String>{
                          'occupied': '$occupiedUnits',
                          'total': '$totalUnits',
                        }),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 8),
                child: Text(
                  'quick_actions'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _QuickActionChip(
                      icon: Icons.add_home_work_outlined,
                      label: 'add_property'.tr,
                      onTap: () => showPropertyFormSheet(context),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionChip(
                      icon: Icons.person_add_alt_1_outlined,
                      label: 'add_tenant'.tr,
                      onTap: () => showTenantFormSheet(context),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionChip(
                      icon: Icons.post_add_rounded,
                      label: 'add_contract'.tr,
                      onTap: () => showContractFormSheet(context),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionChip(
                      icon: Icons.payments_outlined,
                      label: 'add_payment'.tr,
                      onTap: () => showPaymentFormSheet(context),
                    ),
                  ],
                ),
              ),

              // Outstanding Partial Payments Alert Section
              if (partialPayments.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 6),
                  child: Text(
                    'partial_payments_alert'.tr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (final Payment payment in partialPayments.take(3))
                  _CompactPaymentTile(
                    payment: payment,
                    label: controller.contractLabelFor(payment.contractId),
                    onTap: () =>
                        homeController.changeTab(HomeController.paymentsTab),
                  ),
              ],

              // Recent Payments Section
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 6),
                child: Text(
                  'recent_payments'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (recentPayments.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(20),
                    child: Center(
                      child: Text(
                        'no_payments'.tr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
              else
                for (final Payment payment in recentPayments)
                  _CompactPaymentTile(
                    payment: payment,
                    label: controller.contractLabelFor(payment.contractId),
                    onTap: () =>
                        homeController.changeTab(HomeController.paymentsTab),
                  ),
            ],
          ),
        );
      }),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 18, color: scheme.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _CompactPaymentTile extends StatelessWidget {
  const _CompactPaymentTile({
    required this.payment,
    required this.label,
    required this.onTap,
  });

  final Payment payment;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color statusColor;
    switch (payment.status) {
      case PaymentStatus.paid:
        statusColor = AppColors.success;
      case PaymentStatus.partial:
        statusColor = AppColors.warning;
      case PaymentStatus.advance:
        statusColor = AppColors.info;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        title: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${AppFormatters.date(payment.paymentDate)} • '
          '${AppFormatters.money(payment.amountPaid)}',
        ),
        trailing: StatusBadge(
          label: AppOptions.paymentStatusKey(payment.statusCode).tr,
          color: statusColor,
        ),
      ),
    );
  }
}
