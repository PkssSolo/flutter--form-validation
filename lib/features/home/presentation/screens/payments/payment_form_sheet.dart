import 'package:ejari/core/constants/app_colors.dart';
import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/payment.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/payments_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:ejari/features/home/presentation/screens/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Record / Edit Payment modal bottom sheet with live partial and
/// advance payment balance calculation.
///
/// Optional [initialContractId], [initialTotalDue], [initialAmountPaid], and
/// [initialPaymentType] pre-fill the form (e.g., when settling the remaining
/// balance of a partial payment).
Future<void> showPaymentFormSheet(
  BuildContext context, {
  Payment? payment,
  String? initialContractId,
  double? initialTotalDue,
  double? initialAmountPaid,
  String? initialPaymentType,
}) {
  final ContractsController contractsController =
      Get.find<ContractsController>();
  if (payment == null && contractsController.contracts.isEmpty) {
    AppSnackbar.info('no_contracts_for_payment');
    return Future<void>.value();
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PaymentFormSheet(
      payment: payment,
      initialContractId: initialContractId,
      initialTotalDue: initialTotalDue,
      initialAmountPaid: initialAmountPaid,
      initialPaymentType: initialPaymentType,
    ),
  );
}

class PaymentFormSheet extends StatefulWidget {
  const PaymentFormSheet({
    super.key,
    this.payment,
    this.initialContractId,
    this.initialTotalDue,
    this.initialAmountPaid,
    this.initialPaymentType,
  });

  final Payment? payment;
  final String? initialContractId;
  final double? initialTotalDue;
  final double? initialAmountPaid;
  final String? initialPaymentType;

  @override
  State<PaymentFormSheet> createState() => _PaymentFormSheetState();
}

class _PaymentFormSheetState extends State<PaymentFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _totalDueController;
  late final TextEditingController _amountPaidController;
  late final TextEditingController _referenceController;

  late final RxnString _selectedContractId;
  late final RxString _paymentType;
  late final RxString _paymentMethod;
  late final Rx<DateTime> _paymentDate;

  /// Reactive live preview values updated whenever amounts change.
  final RxDouble _previewDue = 0.0.obs;
  final RxDouble _previewPaid = 0.0.obs;
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.payment != null;

  @override
  void initState() {
    super.initState();
    final Payment? p = widget.payment;
    final ContractsController contractsController =
        Get.find<ContractsController>();
    final List<Contract> contracts = contractsController.contracts;

    String? initialContractId = p?.contractId ?? widget.initialContractId;
    if (initialContractId == null ||
        !contracts.any((Contract c) => c.id == initialContractId)) {
      initialContractId = contracts.isNotEmpty ? contracts.first.id : null;
    }

    _selectedContractId = RxnString(initialContractId);
    final String? requestedType = p?.paymentType ?? widget.initialPaymentType;
    _paymentType = (requestedType != null &&
            AppOptions.paymentTypes.contains(requestedType)
        ? requestedType
        : Payment.typeRent).obs;
    _paymentMethod =
        (p != null && AppOptions.paymentMethods.contains(p.paymentMethod)
                ? p.paymentMethod
                : Payment.methodCash)
            .obs;
    _paymentDate = (p?.paymentDate ?? DateTime.now()).obs;

    final Contract? initialContract = initialContractId != null
        ? contractsController.findById(initialContractId)
        : null;
    final double initialDue = p?.totalAmountDue ??
        widget.initialTotalDue ??
        initialContract?.rentAmount ??
        0.0;
    final double? initialPaid = p?.amountPaid ?? widget.initialAmountPaid;

    _totalDueController = TextEditingController(
      text: initialDue > 0 ? AppFormatters.plainNumber(initialDue) : '',
    );
    _amountPaidController = TextEditingController(
      text: initialPaid != null && initialPaid > 0
          ? AppFormatters.plainNumber(initialPaid)
          : '',
    );
    _referenceController =
        TextEditingController(text: p?.referenceNumber ?? '');

    _totalDueController.addListener(_syncPreview);
    _amountPaidController.addListener(_syncPreview);
    _syncPreview();
  }

  @override
  void dispose() {
    _totalDueController.removeListener(_syncPreview);
    _amountPaidController.removeListener(_syncPreview);
    _totalDueController.dispose();
    _amountPaidController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _syncPreview() {
    _previewDue.value =
        AppFormatters.parseDouble(_totalDueController.text) ?? 0.0;
    _previewPaid.value =
        AppFormatters.parseDouble(_amountPaidController.text) ?? 0.0;
  }

  /// Auto-fills `totalAmountDue` from the selected contract when recording a
  /// new Rent or Deposit payment.
  void _autofillDueFromContract() {
    if (_isEditing) return;
    final String? contractId = _selectedContractId.value;
    if (contractId == null) return;
    final Contract? contract =
        Get.find<ContractsController>().findById(contractId);
    if (contract == null) return;

    if (_paymentType.value == Payment.typeRent) {
      _totalDueController.text = AppFormatters.plainNumber(contract.rentAmount);
    } else if (_paymentType.value == Payment.typeDeposit &&
        contract.insuranceAmount > 0) {
      _totalDueController.text =
          AppFormatters.plainNumber(contract.insuranceAmount);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _paymentDate.value = picked;
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedContractId.value == null) return;

    _isSaving.value = true;
    try {
      final PaymentsController controller = Get.find<PaymentsController>();
      final double totalDue =
          AppFormatters.parseDouble(_totalDueController.text) ?? 0.0;
      final double amountPaid =
          AppFormatters.parseDouble(_amountPaidController.text) ?? 0.0;
      final double remaining = controller.calculateRemaining(
        totalAmountDue: totalDue,
        amountPaid: amountPaid,
      );
      final String refText = _referenceController.text.trim();

      final bool saved;
      if (_isEditing) {
        saved = await controller.updatePayment(
          widget.payment!.copyWith(
            contractId: _selectedContractId.value,
            totalAmountDue: totalDue,
            amountPaid: amountPaid,
            remainingBalance: remaining,
            paymentDate: _paymentDate.value,
            paymentMethod: _paymentMethod.value,
            referenceNumber: () => refText.isEmpty ? null : refText,
            paymentType: _paymentType.value,
          ),
        );
      } else {
        saved = await controller.addPayment(
          contractId: _selectedContractId.value!,
          totalAmountDue: totalDue,
          amountPaid: amountPaid,
          paymentDate: _paymentDate.value,
          paymentMethod: _paymentMethod.value,
          referenceNumber: refText,
          paymentType: _paymentType.value,
        );
      }
      if (saved && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      _isSaving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ContractsController contractsController =
        Get.find<ContractsController>();

    return Obx(() {
      final double due = _previewDue.value;
      final double paid = _previewPaid.value;
      final double remaining = Payment.calculateRemainingBalance(
        totalAmountDue: due,
        amountPaid: paid,
      );

      return FormSheetScaffold(
        title: _isEditing ? 'edit_payment'.tr : 'add_payment'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          DropdownButtonFormField<String>(
            value: _selectedContractId.value,
            isExpanded: true,
            validator: (String? v) => v == null ? 'field_required'.tr : null,
            decoration: InputDecoration(
              labelText: 'select_contract'.tr,
              prefixIcon: const Icon(Icons.description_outlined),
            ),
            items: contractsController.contracts
                .map(
                  (Contract contract) => DropdownMenuItem<String>(
                    value: contract.id,
                    child: Text(
                      contractsController.contractDisplayLabel(contract),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              _selectedContractId.value = value;
              _autofillDueFromContract();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _paymentType.value,
                  decoration: InputDecoration(
                    labelText: 'payment_type'.tr,
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: AppOptions.paymentTypes
                      .map(
                        (String code) => DropdownMenuItem<String>(
                          value: code,
                          child: Text(AppOptions.paymentTypeKey(code).tr),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value == null) return;
                    _paymentType.value = value;
                    _autofillDueFromContract();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _paymentMethod.value,
                  decoration: InputDecoration(
                    labelText: 'payment_method'.tr,
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  ),
                  items: AppOptions.paymentMethods
                      .map(
                        (String code) => DropdownMenuItem<String>(
                          value: code,
                          child: Text(AppOptions.paymentMethodKey(code).tr),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) _paymentMethod.value = value;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _totalDueController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.positiveAmount,
                  decoration: InputDecoration(
                    labelText: 'total_amount_due'.tr,
                    prefixIcon: const Icon(Icons.request_quote_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _amountPaidController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.positiveAmount,
                  decoration: InputDecoration(
                    labelText: 'amount_paid'.tr,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                ),
              ),
            ],
          ),
          if (due > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () {
                  _amountPaidController.text = AppFormatters.plainNumber(due);
                },
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text('pay_full'.tr),
              ),
            ),
            _BalancePreviewCard(remainingBalance: remaining),
          ],
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'payment_date'.tr,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              child: Text(AppFormatters.date(_paymentDate.value)),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _referenceController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: '${'reference_number'.tr} (${'optional'.tr})',
              prefixIcon: const Icon(Icons.tag_rounded),
            ),
          ),
        ],
      );
    });
  }
}

/// Live auto-calculation banner showing whether the entered amount results in
/// a Paid, Partial, or Advance payment.
class _BalancePreviewCard extends StatelessWidget {
  const _BalancePreviewCard({required this.remainingBalance});

  final double remainingBalance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isPartial = remainingBalance > 0;
    final bool isAdvance = remainingBalance < 0;

    final Color accent;
    final String statusKey;
    final String valueLabel;
    final double displayAmount;

    if (isPartial) {
      accent = AppColors.warning;
      statusKey = 'payment_status_partial';
      valueLabel = 'remaining_balance'.tr;
      displayAmount = remainingBalance;
    } else if (isAdvance) {
      accent = AppColors.info;
      statusKey = 'payment_status_advance';
      valueLabel = 'advance_amount'.tr;
      displayAmount = -remainingBalance;
    } else {
      accent = AppColors.success;
      statusKey = 'payment_status_paid';
      valueLabel = 'remaining_balance'.tr;
      displayAmount = 0;
    }

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valueLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormatters.money(displayAmount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(label: statusKey.tr, color: accent),
        ],
      ),
    );
  }
}
