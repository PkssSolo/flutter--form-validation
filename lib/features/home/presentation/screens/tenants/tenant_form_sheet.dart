import 'package:ejari/core/utils/app_formatters.dart';
import 'package:ejari/core/utils/app_validators.dart';
import 'package:ejari/features/home/domain/entities/tenant.dart';
import 'package:ejari/features/home/presentation/controllers/tenants_controller.dart';
import 'package:ejari/features/home/presentation/screens/widgets/form_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Opens the Add / Edit Tenant modal bottom sheet.
Future<void> showTenantFormSheet(
  BuildContext context, {
  Tenant? tenant,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TenantFormSheet(tenant: tenant),
  );
}

class TenantFormSheet extends StatefulWidget {
  const TenantFormSheet({super.key, this.tenant});

  final Tenant? tenant;

  @override
  State<TenantFormSheet> createState() => _TenantFormSheetState();
}

class _TenantFormSheetState extends State<TenantFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _familyCountController;
  late final TextEditingController _jobController;
  late final TextEditingController _guaranteesController;
  final RxBool _isSaving = false.obs;

  bool get _isEditing => widget.tenant != null;

  @override
  void initState() {
    super.initState();
    final Tenant? t = widget.tenant;
    _nameController = TextEditingController(text: t?.name ?? '');
    _phoneController = TextEditingController(text: t?.phone ?? '');
    _familyCountController = TextEditingController(
      text: t != null ? '${t.familyCount}' : '1',
    );
    _jobController = TextEditingController(text: t?.job ?? '');
    _guaranteesController = TextEditingController(text: t?.guarantees ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _familyCountController.dispose();
    _jobController.dispose();
    _guaranteesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _isSaving.value = true;
    try {
      final TenantsController controller = Get.find<TenantsController>();
      final int familyCount =
          AppFormatters.parseInt(_familyCountController.text) ?? 0;
      final bool saved;
      if (_isEditing) {
        saved = await controller.updateTenant(
          widget.tenant!.copyWith(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            familyCount: familyCount,
            job: _jobController.text.trim(),
            guarantees: _guaranteesController.text.trim(),
          ),
        );
      } else {
        saved = await controller.addTenant(
          name: _nameController.text,
          phone: _phoneController.text,
          familyCount: familyCount,
          job: _jobController.text,
          guarantees: _guaranteesController.text,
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
        title: _isEditing ? 'edit_tenant'.tr : 'add_tenant'.tr,
        formKey: _formKey,
        isSaving: _isSaving.value,
        onSave: _submit,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            validator: AppValidators.required,
            decoration: InputDecoration(
              labelText: 'tenant_name'.tr,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: AppValidators.phone,
            decoration: InputDecoration(
              labelText: 'tenant_phone'.tr,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _familyCountController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.nonNegativeInt,
                  decoration: InputDecoration(
                    labelText: 'family_count'.tr,
                    prefixIcon: const Icon(Icons.groups_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _jobController,
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.required,
                  decoration: InputDecoration(
                    labelText: 'tenant_job'.tr,
                    prefixIcon: const Icon(Icons.work_outline_rounded),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _guaranteesController,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: '${'guarantees'.tr} (${'optional'.tr})',
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.verified_user_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
