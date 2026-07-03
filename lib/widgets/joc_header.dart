import 'package:flutter/material.dart';

import '../theme/joc_colors.dart';

class JocHeader extends StatelessWidget {
  const JocHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: compact ? 74 : 92,
          height: compact ? 74 : 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: JocColors.green.withValues(alpha: 0.12),
          ),
          child: Icon(
            icon,
            size: compact ? 42 : 52,
            color: JocColors.green,
          ),
        ),
        SizedBox(height: compact ? 14 : 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: JocColors.darkGreen,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black.withValues(alpha: 0.60),
                height: 1.35,
              ),
        ),
      ],
    );
  }
}
