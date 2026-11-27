import 'package:ejari/core/utils/hive_service.dart';
import 'package:ejari/features/pin/presentation/controllers/pin_mode.dart';
import 'package:ejari/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum _PinStep { current, enter, confirm }

/// Handles 4-digit PIN entry for the [PinMode.create], [PinMode.verify] and
/// [PinMode.change] flows.
class PinController extends GetxController {
  PinController(this._hiveService);

  final HiveService _hiveService;

  static const int pinLength = 4;
  static const Duration _submitDelay = Duration(milliseconds: 150);

  /// Digits entered so far for the current step.
  final RxString pin = ''.obs;

  /// Translation key of the current error, or `null` when there is none.
  final RxnString errorKey = RxnString();

  /// Incremented on every failure; the screen uses it to trigger a shake.
  final RxInt errorTick = 0.obs;

  final Rx<_PinStep> _step = _PinStep.enter.obs;

  late final PinMode mode;
  String _firstEntry = '';
  bool _isSubmitting = false;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    mode = args is PinMode
        ? args
        : (_hiveService.hasPin ? PinMode.verify : PinMode.create);
    _step.value = mode == PinMode.change && _hiveService.hasPin
        ? _PinStep.current
        : _PinStep.enter;
  }

  /// Only the change flow (opened from Settings) can be dismissed.
  bool get canGoBack => mode == PinMode.change;

  /// Translation key for the screen title of the current step.
  String get titleKey {
    switch (_step.value) {
      case _PinStep.current:
        return 'pin_current';
      case _PinStep.enter:
        switch (mode) {
          case PinMode.verify:
            return 'pin_enter';
          case PinMode.create:
            return 'pin_create';
          case PinMode.change:
            return 'pin_new';
        }
      case _PinStep.confirm:
        return 'pin_confirm';
    }
  }

  /// Translation key for the subtitle of the current step, if any.
  String? get subtitleKey {
    if (_step.value != _PinStep.enter) return null;
    switch (mode) {
      case PinMode.verify:
        return 'pin_enter_subtitle';
      case PinMode.create:
        return 'pin_create_subtitle';
      case PinMode.change:
        return null;
    }
  }

  void addDigit(int digit) {
    if (_isSubmitting || pin.value.length >= pinLength) return;
    errorKey.value = null;
    pin.value += '$digit';
    if (pin.value.length == pinLength) _submit();
  }

  void removeDigit() {
    if (_isSubmitting || pin.value.isEmpty) return;
    pin.value = pin.value.substring(0, pin.value.length - 1);
  }

  Future<void> _submit() async {
    _isSubmitting = true;
    try {
      // Let the last dot render filled before acting.
      await Future<void>.delayed(_submitDelay);
      final String entered = pin.value;

      switch (_step.value) {
        case _PinStep.current:
          if (_hiveService.verifyPin(entered)) {
            _goToStep(_PinStep.enter);
          } else {
            _fail('pin_wrong');
          }
        case _PinStep.enter:
          if (mode == PinMode.verify) {
            if (_hiveService.verifyPin(entered)) {
              Get.offAllNamed<void>(AppRoutes.home);
            } else {
              _fail('pin_wrong');
            }
          } else {
            _firstEntry = entered;
            _goToStep(_PinStep.confirm);
          }
        case _PinStep.confirm:
          if (entered == _firstEntry) {
            await _hiveService.savePin(entered);
            _onPinSaved();
          } else {
            _firstEntry = '';
            _step.value = _PinStep.enter;
            _fail('pin_mismatch');
          }
      }
    } finally {
      _isSubmitting = false;
    }
  }

  void _goToStep(_PinStep step) {
    _step.value = step;
    pin.value = '';
    errorKey.value = null;
  }

  void _fail(String key) {
    pin.value = '';
    errorKey.value = key;
    errorTick.value++;
    HapticFeedback.mediumImpact();
  }

  void _onPinSaved() {
    if (mode == PinMode.change) {
      Get.back<void>();
      _showSuccess('pin_changed');
    } else {
      Get.offAllNamed<void>(AppRoutes.home);
      _showSuccess('pin_saved');
    }
  }

  void _showSuccess(String messageKey) {
    Get.snackbar(
      'success'.tr,
      messageKey.tr,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }
}
