import 'package:ejari/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Phone-style numeric keypad (1–9, 0 and backspace).
///
/// Always laid out left-to-right, like a phone dial pad, regardless of the
/// app's text direction.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;

  static const List<List<int>> _rows = <List<int>>[
    <int>[1, 2, 3],
    <int>[4, 5, 6],
    <int>[7, 8, 9],
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final List<int> row in _rows)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final int digit in row)
                  _PadKey(label: '$digit', onTap: () => onDigit(digit)),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: _PadKey.size, height: _PadKey.size),
              _PadKey(label: '0', onTap: () => onDigit(0)),
              _PadKey(
                icon: Icons.backspace_outlined,
                semanticLabel: 'delete'.tr,
                onTap: onBackspace,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    this.label,
    this.icon,
    this.semanticLabel,
    required this.onTap,
  });

  static const double size = 72;

  final String? label;
  final IconData? icon;
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isIcon = icon != null;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: isIcon ? AppColors.transparent : scheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: isIcon
                  ? Icon(
                      icon,
                      color: scheme.onSurface,
                      semanticLabel: semanticLabel,
                    )
                  : Text(
                      label ?? '',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
