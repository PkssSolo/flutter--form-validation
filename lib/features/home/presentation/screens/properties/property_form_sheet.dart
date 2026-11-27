import 'package:ejari/core/constants/app_options.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/property.dart';
import 'package:ejari/features/home/presentation/controllers/properties_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Add / Edit Property modal bottom sheet.
Future<void> showPropertyFormSheet(
  BuildContext context, {
  Property? property,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PropertyFormSheet(property: property),
  );
}

class PropertyFormSheet extends StatefulWidget {
  const PropertyFormSheet({super.key, this.property});

  final Property? property;

  @override
  State<PropertyFormSheet> createState() => _PropertyFormSheetState();
}

class _PropertyFormSheetState extends State<PropertyFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _zoneController;
  late final TextEditingController _descriptionController;

  late final RxString _selectedType;
  late final RxString _selectedStatus;
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.property != null;

  @override
  void initState() {
    super.initState();
    final Property? p = widget.property;
    _nameController = TextEditingController(text: p?.name ?? '');
    _zoneController = TextEditingController(text: p?.zoneId ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _selectedType = (p != null && AppOptions.propertyTypes.contains(p.type)
            ? p.type
            : Property.typeResidential)
        .obs;
    _selectedStatus =
        (p != null && AppOptions.occupancyStatuses.contains(p.status)
                ? p.status
                : Property.statusAvailable)
            .obs;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _zoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _isSaving.value = true;
    try {
      final PropertiesController controller = Get.find<PropertiesController>();
      final bool saved;
      if (_isEditing) {
        final String desc = _descriptionController.text.trim();
        saved = await controller.updateProperty(
          widget.property!.copyWith(
            name: _nameController.text.trim(),
            type: _selectedType.value,
            description: () => desc.isEmpty ? null : desc,
            status: _selectedStatus.value,
            zoneId: _zoneController.text.trim(),
          ),
        );
      } else {
        saved = await controller.addProperty(
          name: _nameController.text,
          type: _selectedType.value,
          description: _descriptionController.text,
          status: _selectedStatus.value,
          zoneId: _zoneController.text,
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
        title: _isEditing ? 'edit_property'.tr : 'add_property'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            validator: AppValidators.required,
            decoration: InputDecoration(
              labelText: 'property_name'.tr,
              prefixIcon: const Icon(Icons.apartment_rounded),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedType.value,
            decoration: InputDecoration(
              labelText: 'property_type'.tr,
              prefixIcon: const Icon(Icons.category_outlined),
            ),
            items: AppOptions.propertyTypes
                .map(
                  (String code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(AppOptions.propertyTypeKey(code).tr),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) _selectedType.value = value;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _zoneController,
            textInputAction: TextInputAction.next,
            validator: AppValidators.required,
            decoration: InputDecoration(
              labelText: 'zone'.tr,
              prefixIcon: const Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedStatus.value,
            decoration: InputDecoration(
              labelText: 'property_status'.tr,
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
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: '${'property_description'.tr} (${'optional'.tr})',
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
