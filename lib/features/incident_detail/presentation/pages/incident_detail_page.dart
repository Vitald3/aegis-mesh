import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../command_center/domain/entities/incident.dart';

class IncidentDetailPage extends StatelessWidget {
  const IncidentDetailPage({required this.incident, super.key});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final color = switch (incident.severity) {
      IncidentSeverity.critical => AegisColors.danger,
      IncidentSeverity.elevated => AegisColors.amber,
      IncidentSeverity.stable => AegisColors.cyan,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(incident.id),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              StatusPill(label: incident.severity.name, color: color),
              const Spacer(),
              Text(
                'SYNCED • ${(incident.signalQuality * 100).round()}%',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AegisColors.textMuted,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            incident.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.8,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '${incident.location}  •  Priority corridor',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AegisColors.textMuted,
                ),
          ),
          const SizedBox(height: 26),
          _ImpactPanel(incident: incident, color: color),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Decision timeline'),
          const SizedBox(height: 12),
          const _TimelineItem(
            time: 'T+00:02',
            title: 'Risk model escalated',
            body:
                'Wind vector and thermal telemetry crossed the critical evacuation threshold.',
          ),
          const _TimelineItem(
            time: 'T+00:06',
            title: 'Route recalculated',
            body:
                'Primary corridor marked unsafe. Field units received an offline route patch through mesh relay.',
          ),
          const _TimelineItem(
            time: 'T+00:09',
            title: 'Units acknowledged',
            body:
                'Six response teams confirmed task receipt. Two units remain asynchronous.',
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AegisColors.mint,
              foregroundColor: AegisColors.background,
              minimumSize: const Size.fromHeight(54),
            ),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('ISSUE FIELD DIRECTIVE'),
          ),
        ],
      ),
    );
  }
}

class _ImpactPanel extends StatelessWidget {
  const _ImpactPanel({required this.incident, required this.color});

  final Incident incident;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AegisColors.surface,
        border: Border.all(color: AegisColors.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.radar_rounded, color: color),
              const Spacer(),
              Text(
                'IMPACT MODEL',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.4,
                      color: AegisColors.textMuted,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _ImpactMetric(
                  value: '${incident.peopleAtRisk}',
                  label: 'PEOPLE AT RISK',
                ),
              ),
              Expanded(
                child: _ImpactMetric(
                  value: '${incident.unitsAssigned}',
                  label: 'UNITS ASSIGNED',
                ),
              ),
              Expanded(
                child: _ImpactMetric(
                  value: '${(incident.signalQuality * 100).round()}%',
                  label: 'LINK QUALITY',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactMetric extends StatelessWidget {
  const _ImpactMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AegisColors.textMuted,
                fontSize: 9,
                height: 1.2,
              ),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.time,
    required this.title,
    required this.body,
  });

  final String time;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              time,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AegisColors.mint,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AegisColors.mint,
                ),
              ),
              Expanded(
                child: Container(width: 1, color: AegisColors.border),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AegisColors.textMuted,
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
