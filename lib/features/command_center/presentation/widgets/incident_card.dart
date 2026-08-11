import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../incident_detail/presentation/pages/incident_detail_page.dart';
import '../../domain/entities/incident.dart';

class IncidentCard extends StatelessWidget {
  const IncidentCard({required this.incident, super.key});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final color = switch (incident.severity) {
      IncidentSeverity.critical => AegisColors.danger,
      IncidentSeverity.elevated => AegisColors.amber,
      IncidentSeverity.stable => AegisColors.cyan,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => IncidentDetailPage(incident: incident),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AegisColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AegisColors.border),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .11),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _kindIcon(incident.kind),
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        incident.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${incident.id}  •  ${incident.location}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AegisColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                StatusPill(label: incident.severity.name, color: color),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _MiniMetric(
                  icon: Icons.people_alt_outlined,
                  value: '${incident.peopleAtRisk}',
                  label: 'at risk',
                ),
                const SizedBox(width: 18),
                _MiniMetric(
                  icon: Icons.local_police_outlined,
                  value: '${incident.unitsAssigned}',
                  label: 'units',
                ),
                const Spacer(),
                Text(
                  '${(incident.signalQuality * 100).round()}% signal',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AegisColors.textMuted,
                      ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AegisColors.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _kindIcon(IncidentKind kind) => switch (kind) {
        IncidentKind.wildfire => Icons.local_fire_department_outlined,
        IncidentKind.gridFailure => Icons.electric_bolt_outlined,
        IncidentKind.flood => Icons.water_outlined,
        IncidentKind.medical => Icons.medical_services_outlined,
        IncidentKind.infrastructure => Icons.apartment_outlined,
      };
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AegisColors.textMuted),
        const SizedBox(width: 5),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AegisColors.textMuted,
              ),
        ),
      ],
    );
  }
}
