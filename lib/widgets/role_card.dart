import 'package:flutter/material.dart';

class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  static const _green = Color(0xFF2F7D4F);
  static const _darkGreen = Color(0xFF123D2A);

  @override
  Widget build(BuildContext context) {
    final backgroundColor = primary ? _green : const Color(0xFFFFFCF2);
    final foregroundColor = primary ? Colors.white : _darkGreen;
    final subtitleColor = primary ? Colors.white70 : Colors.black54;

    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: primary ? _green : _green.withValues(alpha: 0.20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: primary ? 0.16 : 0.08),
              blurRadius: primary ? 18 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary
                    ? Colors.white.withValues(alpha: 0.16)
                    : _green.withValues(alpha: 0.12),
              ),
              child: Icon(
                icon,
                color: foregroundColor,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: foregroundColor,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: subtitleColor,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary
                    ? Colors.white
                    : _green.withValues(alpha: 0.10),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                color: primary ? _darkGreen : _green,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
