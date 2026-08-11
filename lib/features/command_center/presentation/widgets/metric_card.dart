import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.emphasis,
    super.key,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color emphasis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AegisColors.surface,
        border: Border.all(color: AegisColors.border),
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
    );
  }
}
