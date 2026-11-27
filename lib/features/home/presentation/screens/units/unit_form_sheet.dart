import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/unit.dart';
import 'package:ejari/features/home/presentation/controllers/units_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Add / Edit Unit modal bottom sheet for [propertyId].
Future<void> showUnitFormSheet(
  BuildContext context, {
  required String propertyId,
  Unit? unit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => UnitFormSheet(propertyId: propertyId, unit: unit),
  );
}

class UnitFormSheet extends StatefulWidget {
  const UnitFormSheet({
    super.key,
    required this.propertyId,
    this.unit,
  });

  final String propertyId;
  final Unit? unit;

  @override
  State<UnitFormSheet> createState() => _UnitFormSheetState();
}

class _UnitFormSheetState extends State<UnitFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final RxString _selectedStandard;
  late final RxString _selectedStatus;
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.unit != null;

  @override
  void initState() {
    super.initState();
    final Unit? u = widget.unit;
    _nameController = TextEditingController(text: u?.name ?? '');
    _selectedStandard =
        (u != null && AppOptions.unitStandards.contains(u.standard)
                ? u.standard
                : Unit.standardRegular)
            .obs;
    _selectedStatus =
        (u != null && AppOptions.occupancyStatuses.contains(u.status)
                ? u.status
                : Unit.statusAvailable)
            .obs;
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
      final UnitsController controller = Get.find<UnitsController>();
      final bool saved;
      if (_isEditing) {
        saved = await controller.updateUnit(
          widget.unit!.copyWith(
            name: _nameController.text.trim(),
            standard: _selectedStandard.value,
            status: _selectedStatus.value,
          ),
        );
      } else {
        saved = await controller.addUnit(
          propertyId: widget.propertyId,
          name: _nameController.text,
          standard: _selectedStandard.value,
          status: _selectedStatus.value,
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
    return Obx(
      () => FormSheetScaffold(
        title: _isEditing ? 'edit_unit'.tr : 'add_unit'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            validator: AppValidators.required,
            decoration: InputDecoration(
              labelText: 'unit_name'.tr,
              prefixIcon: const Icon(Icons.meeting_room_outlined),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedStandard.value,
            decoration: InputDecoration(
              labelText: 'unit_standard'.tr,
              prefixIcon: const Icon(Icons.star_outline_rounded),
            ),
            items: AppOptions.unitStandards
                .map(
                  (String code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(AppOptions.unitStandardKey(code).tr),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) _selectedStandard.value = value;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedStatus.value,
            decoration: InputDecoration(
              labelText: 'unit_status'.tr,
              prefixIcon: const Icon(Icons.flag_outlined),
            ),
            items: AppOptions.occupancyStatuses
                .map(
                  (String code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(AppOptions.occupancyStatusKey(code).tr),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) _selectedStatus.value = value;
            },
          ),
        ],
      ),
    );
  }
}
