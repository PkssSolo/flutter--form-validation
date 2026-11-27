import 'package:ejari/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Row of [length] dots; the first [filled] dots are filled.
/// All dots turn to the error color when [hasError] is `true`.
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.hasError = false,
  });

  final int length;
  final int filled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color activeColor = hasError ? scheme.error : scheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(length, (index) {
        final bool isFilled = index < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsetsDirectional.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? activeColor : AppColors.transparent,
            border: Border.all(
              color: isFilled || hasError
                  ? activeColor
                  : scheme.onSurfaceVariant,
              width: 2,
            ),
          ),
        );
      }),
    );
  }
}
