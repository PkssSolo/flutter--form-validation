import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/core/utils/app_snackbar.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/contract.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/presentation/controllers/contracts_controller.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Add / Edit Contract modal bottom sheet after verifying that at
/// least one tenant and one unit exist.
Future<void> showContractFormSheet(
  BuildContext context, {
  Contract? contract,
}) {
  final TenantsController tenantsController = Get.find<TenantsController>();
  final UnitsController unitsController = Get.find<UnitsController>();

  if (contract == null) {
    if (tenantsController.tenants.isEmpty) {
      AppSnackbar.info('no_tenants_for_contract');
      return Future<void>.value();
    }
    if (unitsController.units.isEmpty) {
      AppSnackbar.info('no_units_for_contract');
      return Future<void>.value();
    }
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ContractFormSheet(contract: contract),
  );
}

class ContractFormSheet extends StatefulWidget {
  const ContractFormSheet({super.key, this.contract});

  final Contract? contract;

  @override
  State<ContractFormSheet> createState() => _ContractFormSheetState();
}

class _ContractFormSheetState extends State<ContractFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _rentController;
  late final TextEditingController _insuranceController;
  late final TextEditingController _dueDateController;
  late final TextEditingController _witnessesController;
  late final TextEditingController _conditionsController;

  late final RxnString _selectedTenantId;
  late final RxnString _selectedUnitId;
  late final Rx<DateTime> _startDate;
  late final Rx<DateTime> _endDate;
  final RxnString _dateErrorKey = RxnString();
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.contract != null;

  @override
  void initState() {
    super.initState();
    final Contract? c = widget.contract;
    final TenantsController tenantsController = Get.find<TenantsController>();
    final UnitsController unitsController = Get.find<UnitsController>();

    final DateTime now = DateTime.now();
    final DateTime defaultStart = DateTime(now.year, now.month, now.day);
    final DateTime defaultEnd = DateTime(now.year + 1, now.month, now.day);

    _startDate = (c?.startDate ?? defaultStart).obs;
    _endDate = (c?.endDate ?? defaultEnd).obs;

    final List<Tenant> tenants = tenantsController.tenants;
    final List<Unit> units = unitsController.units;

    String? initialTenant = c?.tenantId;
    if (initialTenant == null ||
        !tenants.any((Tenant t) => t.id == initialTenant)) {
      initialTenant = tenants.isNotEmpty ? tenants.first.id : null;
    }

    String? initialUnit = c?.unitId;
    if (initialUnit == null || !units.any((Unit u) => u.id == initialUnit)) {
      final List<Unit> available = unitsController.availableUnits;
      initialUnit = available.isNotEmpty
          ? available.first.id
          : (units.isNotEmpty ? units.first.id : null);
    }

    _selectedTenantId = RxnString(initialTenant);
    _selectedUnitId = RxnString(initialUnit);

    _rentController = TextEditingController(
      text: c != null ? AppFormatters.plainNumber(c.rentAmount) : '',
    );
    _insuranceController = TextEditingController(
      text: c != null ? AppFormatters.plainNumber(c.insuranceAmount) : '0',
    );
    _dueDateController = TextEditingController(
      text: c != null ? '${c.dueDate}' : '${defaultStart.day}',
    );
    _witnessesController = TextEditingController(text: c?.witnesses ?? '');
    _conditionsController =
        TextEditingController(text: c?.specialConditions ?? '');
  }

  @override
  void dispose() {
    _rentController.dispose();
    _insuranceController.dispose();
    _dueDateController.dispose();
    _witnessesController.dispose();
    _conditionsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime current = isStart ? _startDate.value : _endDate.value;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    if (isStart) {
      _startDate.value = picked;
    } else {
      _endDate.value = picked;
    }
    _validateDates();
  }

  bool _validateDates() {
    final DateTime start = DateTime(
      _startDate.value.year,
      _startDate.value.month,
      _startDate.value.day,
    );
    final DateTime end = DateTime(
      _endDate.value.year,
      _endDate.value.month,
      _endDate.value.day,
    );
    if (!end.isAfter(start)) {
      _dateErrorKey.value = 'end_before_start';
      return false;
    }
    _dateErrorKey.value = null;
    return true;
  }

  Future<void> _submit() async {
    final bool validForm = _formKey.currentState?.validate() ?? false;
    final bool validDates = _validateDates();
    if (!validForm || !validDates) return;
    if (_selectedTenantId.value == null || _selectedUnitId.value == null) {
      return;
    }

    _isSaving.value = true;
    try {
      final ContractsController controller = Get.find<ContractsController>();
      final double rent = AppFormatters.parseDouble(_rentController.text) ?? 0;
      final double insurance =
          AppFormatters.parseDouble(_insuranceController.text) ?? 0;
      final int dueDate = AppFormatters.parseInt(_dueDateController.text) ?? 1;

      final bool saved;
      if (_isEditing) {
        saved = await controller.updateContract(
          widget.contract!.copyWith(
            tenantId: _selectedTenantId.value,
            unitId: _selectedUnitId.value,
            startDate: _startDate.value,
            endDate: _endDate.value,
            rentAmount: rent,
            insuranceAmount: insurance,
            witnesses: _witnessesController.text.trim(),
            specialConditions: _conditionsController.text.trim(),
            dueDate: dueDate,
          ),
        );
      } else {
        saved = await controller.addContract(
          tenantId: _selectedTenantId.value!,
          unitId: _selectedUnitId.value!,
          startDate: _startDate.value,
          endDate: _endDate.value,
          rentAmount: rent,
          insuranceAmount: insurance,
          witnesses: _witnessesController.text,
          specialConditions: _conditionsController.text,
          dueDate: dueDate,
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TenantsController tenantsController = Get.find<TenantsController>();
    final UnitsController unitsController = Get.find<UnitsController>();
    final ContractsController contractsController =
        Get.find<ContractsController>();

    return Obx(
      () => FormSheetScaffold(
        title: _isEditing ? 'edit_contract'.tr : 'add_contract'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          DropdownButtonFormField<String>(
            value: _selectedTenantId.value,
            isExpanded: true,
            validator: (String? v) => v == null ? 'field_required'.tr : null,
            decoration: InputDecoration(
              labelText: 'select_tenant'.tr,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            items: tenantsController.tenants
                .map(
                  (Tenant tenant) => DropdownMenuItem<String>(
                    value: tenant.id,
                    child: Text(
                      '${tenant.name} (${tenant.phone})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (String? value) => _selectedTenantId.value = value,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedUnitId.value,
            isExpanded: true,
            validator: (String? v) => v == null ? 'field_required'.tr : null,
            decoration: InputDecoration(
              labelText: 'select_unit'.tr,
              prefixIcon: const Icon(Icons.meeting_room_outlined),
            ),
            items: unitsController.units
                .map(
                  (Unit unit) => DropdownMenuItem<String>(
                    value: unit.id,
                    child: Text(
                      '${contractsController.unitLabelFor(unit.id)} '
                      '(${AppOptions.occupancyStatusKey(unit.status).tr})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (String? value) => _selectedUnitId.value = value,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DatePickerTile(
                  label: 'start_date'.tr,
                  value: AppFormatters.date(_startDate.value),
                  onTap: () => _pickDate(isStart: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DatePickerTile(
                  label: 'end_date'.tr,
                  value: AppFormatters.date(_endDate.value),
                  onTap: () => _pickDate(isStart: false),
                ),
              ),
            ],
          ),
          if (_dateErrorKey.value != null) ...[
            const SizedBox(height: 6),
            Text(
              _dateErrorKey.value!.tr,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _rentController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.positiveAmount,
                  decoration: InputDecoration(
                    labelText: 'rent_amount'.tr,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _insuranceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.nonNegativeAmount,
                  decoration: InputDecoration(
                    labelText: 'insurance_amount'.tr,
                    prefixIcon: const Icon(Icons.shield_outlined),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _dueDateController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            validator: AppValidators.dueDate,
            decoration: InputDecoration(
              labelText: 'due_date'.tr,
              prefixIcon: const Icon(Icons.event_repeat_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _witnessesController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: '${'witnesses'.tr} (${'optional'.tr})',
              prefixIcon: const Icon(Icons.people_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _conditionsController,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: '${'special_conditions'.tr} (${'optional'.tr})',
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.gavel_outlined),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
