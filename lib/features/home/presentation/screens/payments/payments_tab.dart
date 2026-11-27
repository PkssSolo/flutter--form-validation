import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/payments_controller.dart';
import 'package:ejari/features/home/presentation/screens/payments/payment_form_sheet.dart';
import 'package:ejari/features/home/presentation/screens/widgets/confirm_delete_dialog.dart';
import 'package:ejari/features/home/presentation/screens/widgets/empty_state_widget.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Payments Tab: records full, partial, and advance payments, displays
/// financial totals, and filters payments by settlement status and type.
class PaymentsTab extends GetView<PaymentsController> {
  const PaymentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ContractsController contractsController =
        Get.find<ContractsController>();

    return Scaffold(
      appBar: AppBar(title: Text('payments'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_payments',
        onPressed: () => showPaymentFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text('add_payment'.tr),
      ),
      body: Column(
        children: [
          Obx(
            () => _PaymentsSummaryBanner(
              totalCollected: controller.totalCollected,
              totalPending: controller.totalPending,
              totalAdvance: controller.totalAdvanceCredit,
            ),
          ),
          _PaymentsFilterBar(controller: controller),
          Expanded(
            child: Obx(() {
              // Track contracts so resolved contract labels stay up to date.
              contractsController.contracts.length;

              if (controller.isLoading.value && controller.payments.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.payments.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.payments_outlined,
                  title: 'no_payments'.tr,
                  subtitle: 'no_payments_hint'.tr,
                  actionLabel: 'add_payment'.tr,
                  onAction: () => showPaymentFormSheet(context),
                );
              }
              final List<Payment> items = controller.filteredPayments;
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
                  final Payment payment = items[index];
                  return _PaymentCard(
                    payment: payment,
                    contractLabel:
                        controller.contractLabelFor(payment.contractId),
                    onEdit: () =>
                        showPaymentFormSheet(context, payment: payment),
                    onRecordRemaining: payment.isPartial
                        ? () => showPaymentFormSheet(
                              context,
                              initialContractId: payment.contractId,
                              initialTotalDue: payment.pendingAmount,
                              initialAmountPaid: payment.pendingAmount,
                              initialPaymentType: payment.paymentType,
                            )
                        : null,
                    onDelete: () async {
                      final bool confirmed = await showConfirmDeleteDialog(
                        context: context,
                        messageKey: 'delete_payment_confirm',
                      );
                      if (confirmed) {
                        await controller.deletePayment(payment.id);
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

class _PaymentsSummaryBanner extends StatelessWidget {
  const _PaymentsSummaryBanner({
    required this.totalCollected,
    required this.totalPending,
    required this.totalAdvance,
  });

  final double totalCollected;
  final double totalPending;
  final double totalAdvance;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Row(
          children: [
            Expanded(
              child: _SummaryMetric(
                label: 'total_collected'.tr,
                value: AppFormatters.money(totalCollected),
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryMetric(
                label: 'pending_balance'.tr,
                value: AppFormatters.money(totalPending),
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryMetric(
                label: 'advance_credit'.tr,
                value: AppFormatters.money(totalAdvance),
                color: AppColors.info,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _PaymentsFilterBar extends StatelessWidget {
  const _PaymentsFilterBar({required this.controller});

  final PaymentsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        child: Row(
          children: [
            ChoiceChip(
              label: Text('all'.tr),
              selected:
                  controller.statusFilter.value == PaymentsController.filterAll &&
                      controller.typeFilter.value == PaymentsController.filterAll,
              onSelected: (_) {
                controller.statusFilter.value = PaymentsController.filterAll;
                controller.typeFilter.value = PaymentsController.filterAll;
              },
            ),
            const SizedBox(width: 8),
            for (final String status in AppOptions.paymentStatuses) ...[
              ChoiceChip(
                label: Text(AppOptions.paymentStatusKey(status).tr),
                selected: controller.statusFilter.value == status,
                onSelected: (bool selected) {
                  controller.statusFilter.value =
                      selected ? status : PaymentsController.filterAll;
                },
              ),
              const SizedBox(width: 8),
            ],
            for (final String type in AppOptions.paymentTypes) ...[
              ChoiceChip(
                label: Text(AppOptions.paymentTypeKey(type).tr),
                selected: controller.typeFilter.value == type,
                onSelected: (bool selected) {
                  controller.typeFilter.value =
                      selected ? type : PaymentsController.filterAll;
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

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.contractLabel,
    required this.onEdit,
    this.onRecordRemaining,
    required this.onDelete,
  });

  final Payment payment;
  final String contractLabel;
  final VoidCallback onEdit;
  final VoidCallback? onRecordRemaining;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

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
                        contractLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.date(payment.paymentDate),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: AppOptions.paymentStatusKey(payment.statusCode).tr,
                  color: statusColor,
                ),
                PopupMenuButton<String>(
                  onSelected: (String value) {
                    if (value == 'remaining') onRecordRemaining?.call();
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => <PopupMenuEntry<String>>[
                    if (onRecordRemaining != null)
                      PopupMenuItem<String>(
                        value: 'remaining',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.add_task_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 8),
                            Text('record_remaining'.tr),
                          ],
                        ),
                      ),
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
                  child: _AmountColumn(
                    label: 'amount_paid'.tr,
                    value: AppFormatters.money(payment.amountPaid),
                    color: AppColors.success,
                  ),
                ),
                Expanded(
                  child: _AmountColumn(
                    label: 'total_amount_due'.tr,
                    value: AppFormatters.money(payment.totalAmountDue),
                  ),
                ),
                Expanded(
                  child: _AmountColumn(
                    label: payment.isAdvance
                        ? 'advance_amount'.tr
                        : 'remaining_balance'.tr,
                    value: AppFormatters.money(
                      payment.isAdvance
                          ? payment.advanceCredit
                          : payment.pendingAmount,
                    ),
                    color: statusColor,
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
                  label: AppOptions.paymentTypeKey(payment.paymentType).tr,
                  color: scheme.primary,
                ),
                StatusBadge(
                  label: AppOptions.paymentMethodKey(payment.paymentMethod).tr,
                  color: AppColors.info,
                  icon: payment.paymentMethod == Payment.methodEWallet
                      ? Icons.account_balance_wallet_outlined
                      : Icons.payments_outlined,
                ),
                if (payment.referenceNumber != null &&
                    payment.referenceNumber!.isNotEmpty)
                  StatusBadge(
                    label: '#${payment.referenceNumber}',
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  const _AmountColumn({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
