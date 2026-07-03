import 'package:flutter/material.dart';

import '../theme/joc_colors.dart';

class JocStatCard extends StatelessWidget {
  const JocStatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color = JocColors.green,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.08),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: color.withValues(alpha: 0.22),
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: color,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}
