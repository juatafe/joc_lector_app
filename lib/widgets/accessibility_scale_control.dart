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

class AccessibilityScaleControl extends StatefulWidget {
  const AccessibilityScaleControl({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<AccessibilityScaleControl> createState() =>
      _AccessibilityScaleControlState();
}

class _AccessibilityScaleControlState extends State<AccessibilityScaleControl> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: _expanded
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _option('A−', 'Text normal', AccessibilityScale.normal),
                _option('A', 'Text gran', AccessibilityScale.large),
                _option('A+', 'Text molt gran', AccessibilityScale.extraLarge),
              ],
            )
          : Semantics(
              button: true,
              label: 'Canviar la mida del text',
              child: InkWell(
                onTap: () => setState(() => _expanded = true),
                child: const SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: Text(
                      'A',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _option(String label, String semanticLabel, double scale) {
    return _ScaleOption(
      label: label,
      semanticLabel: semanticLabel,
      selected: widget.value == scale,
      onTap: () {
        widget.onChanged(scale);
        setState(() => _expanded = false);
      },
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
