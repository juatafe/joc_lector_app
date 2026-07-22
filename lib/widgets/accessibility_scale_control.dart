import 'package:flutter/material.dart';

abstract final class AccessibilityScale {
  static const double normal = 1;
  static const double large = 1.15;
  static const double extraLarge = 1.3;

  static const values = <double>[normal, large, extraLarge];

  static double normalise(double value) => values.reduce(
    (closest, candidate) => (candidate - value).abs() < (closest - value).abs()
        ? candidate
        : closest,
  );
}

class AccessibilityScaleControl extends StatelessWidget {
  const AccessibilityScaleControl({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScaleOption(
            label: 'A−',
            semanticLabel: 'Text normal',
            selected: value == AccessibilityScale.normal,
            onTap: () => onChanged(AccessibilityScale.normal),
          ),
          _ScaleOption(
            label: 'A',
            semanticLabel: 'Text gran',
            selected: value == AccessibilityScale.large,
            onTap: () => onChanged(AccessibilityScale.large),
          ),
          _ScaleOption(
            label: 'A+',
            semanticLabel: 'Text molt gran',
            selected: value == AccessibilityScale.extraLarge,
            onTap: () => onChanged(AccessibilityScale.extraLarge),
          ),
        ],
      ),
    );
  }
}

class _ScaleOption extends StatelessWidget {
  const _ScaleOption({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          color: selected ? colors.primaryContainer : null,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? colors.onPrimaryContainer : colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
