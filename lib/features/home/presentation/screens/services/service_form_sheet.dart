import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/service.dart';
import 'package:ejari/features/home/presentation/controllers/services_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Add / Edit Service modal bottom sheet for [unitId].
Future<void> showServiceFormSheet(
  BuildContext context, {
  required String unitId,
  Service? service,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ServiceFormSheet(unitId: unitId, service: service),
  );
}

class ServiceFormSheet extends StatefulWidget {
  const ServiceFormSheet({
    super.key,
    required this.unitId,
    this.service,
  });

  final String unitId;
  final Service? service;

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  static const List<String> _presetKeys = <String>[
    'service_water',
    'service_electricity',
    'service_security',
    'service_internet',
    'service_maintenance',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final RxString _calculationType;
  late final RxBool _isIncludedInRent;
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();
    final Service? s = widget.service;
    _nameController = TextEditingController(text: s?.name ?? '');
    _calculationType = (s != null &&
            AppOptions.serviceCalculationTypes.contains(s.calculationType)
        ? s.calculationType
        : Service.calculationFixed).obs;
    _isIncludedInRent = (s?.isIncludedInRent ?? true).obs;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _isSaving.value = true;
    try {
      final ServicesController controller = Get.find<ServicesController>();
      final bool saved;
      if (_isEditing) {
        saved = await controller.updateService(
          widget.service!.copyWith(
            name: _nameController.text.trim(),
            calculationType: _calculationType.value,
            isIncludedInRent: _isIncludedInRent.value,
          ),
        );
      } else {
        saved = await controller.addService(
          unitId: widget.unitId,
          name: _nameController.text,
          calculationType: _calculationType.value,
          isIncludedInRent: _isIncludedInRent.value,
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

    return Obx(
      () => FormSheetScaffold(
        title: _isEditing ? 'edit_service'.tr : 'add_service'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _presetKeys
                .map(
                  (String key) => ActionChip(
                    label: Text(key.tr),
                    onPressed: () {
                      _nameController.text = key.tr;
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            validator: AppValidators.required,
            decoration: InputDecoration(
              labelText: 'service_name'.tr,
              prefixIcon: const Icon(Icons.electrical_services_rounded),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _calculationType.value,
            decoration: InputDecoration(
              labelText: 'service_calculation_type'.tr,
              prefixIcon: const Icon(Icons.calculate_outlined),
            ),
            items: AppOptions.serviceCalculationTypes
                .map(
                  (String code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(AppOptions.serviceCalculationTypeKey(code).tr),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value == null) return;
              _calculationType.value = value;
              // Default fixed services to included in rent and metered services
              // to separate bills; landlord can still override manually below.
              _isIncludedInRent.value = value == Service.calculationFixed;
            },
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.dividerColor),
            ),
            child: SwitchListTile(
              value: _isIncludedInRent.value,
              onChanged: (bool value) => _isIncludedInRent.value = value,
              title: Text('is_included_in_rent'.tr),
              subtitle: Text(
                _isIncludedInRent.value
                    ? 'service_included_hint'.tr
                    : 'service_separate_hint'.tr,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
