import 'package:flutter/material.dart';

import '../theme/joc_colors.dart';

class JocActionCard extends StatelessWidget {
  const JocActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.danger = false,
    this.warning = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int? badge;
  final bool danger;
  final bool warning;

  Color get _mainColor {
    if (danger) return JocColors.danger;
    if (warning) return JocColors.warning;
    return JocColors.green;
  }

  Color get _backgroundColor {
    if (danger) return JocColors.danger.withValues(alpha: 0.08);
    if (warning) return JocColors.warning.withValues(alpha: 0.08);
    return JocColors.card;
  }

  @override
  Widget build(BuildContext context) {
    final hasBadge = badge != null && badge! > 0;

    return Card(
      color: _backgroundColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: _mainColor.withValues(alpha: hasBadge ? 0.45 : 0.16),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _mainColor.withValues(alpha: 0.13),
                    ),
                    child: Icon(
                      icon,
                      color: _mainColor,
                      size: 30,
                    ),
                  ),
                  if (hasBadge)
                    Positioned(
                      right: -8,
                      top: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: JocColors.danger,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${badge!}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: JocColors.darkGreen,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.black54,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: _mainColor,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
