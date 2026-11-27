import 'dart:math' as math;

import 'package:ejari/features/pin/presentation/controllers/pin_controller.dart';
import 'package:ejari/features/pin/presentation/screens/widgets/number_pad.dart';
import 'package:ejari/features/pin/presentation/screens/widgets/pin_dots.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// PIN entry screen used for creating, verifying and changing the PIN.
class PinScreen extends GetView<PinController> {
  const PinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return PopScope(
      canPop: controller.canGoBack,
      child: Scaffold(
        appBar: controller.canGoBack
            ? AppBar(title: Text('change_pin'.tr))
            : null,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 36,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => Text(
                    controller.titleKey.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Text(
                    controller.subtitleKey?.tr ?? '',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Obx(
                  () => _ShakeOnError(
                    trigger: controller.errorTick.value,
                    child: PinDots(
                      length: PinController.pinLength,
                      filled: controller.pin.value.length,
                      hasError: controller.errorKey.value != null,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 24,
                  child: Obx(
                    () => Text(
                      controller.errorKey.value?.tr ?? '',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                NumberPad(
                  onDigit: controller.addDigit,
                  onBackspace: controller.removeDigit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Plays a short horizontal shake every time [trigger] changes (except 0).
class _ShakeOnError extends StatelessWidget {
  const _ShakeOnError({required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  static const double _amplitude = 12;

  @override
  Widget build(BuildContext context) {
    if (trigger == 0) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(trigger),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      builder: (context, value, child) => Transform.translate(
        offset: Offset(
          math.sin(value * math.pi * 4) * _amplitude * (1 - value),
          0,
        ),
        child: child,
      ),
      child: child,
    );
  }
}
