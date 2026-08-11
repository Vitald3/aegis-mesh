import 'package:flutter/material.dart';

import '../theme/aegis_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.8,
                  color: AegisColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailing case final widget?) widget,
      ],
    );
  }
}
