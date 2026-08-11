import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.emphasis,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color emphasis;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? emphasis.withValues(alpha: .8) : AegisColors.border;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected
                ? emphasis.withValues(alpha: .08)
                : AegisColors.surface,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 19, color: emphasis),
              const SizedBox(height: 16),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AegisColors.textMuted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
