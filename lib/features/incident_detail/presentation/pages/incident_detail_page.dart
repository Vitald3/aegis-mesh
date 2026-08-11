import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../command_center/domain/entities/incident.dart';
import '../models/field_directive_draft.dart';
import '../widgets/field_directive_sheet.dart';

class IncidentDetailPage extends StatefulWidget {
  const IncidentDetailPage({required this.incident, super.key});

  final Incident incident;

  @override
  State<IncidentDetailPage> createState() => _IncidentDetailPageState();
}

class _IncidentDetailPageState extends State<IncidentDetailPage> {
  bool _acknowledged = false;
  final List<_QueuedDirective> _queuedDirectives = [];

  Incident get incident => widget.incident;

  Future<void> _handleMenuAction(_IncidentMenuAction action) async {
    switch (action) {
      case _IncidentMenuAction.copyId:
        await Clipboard.setData(ClipboardData(text: incident.id));
        if (!mounted) return;
        _showMessage('Incident ID copied.');
        return;
      case _IncidentMenuAction.copyBrief:
        final brief = '${incident.id} — ${incident.title}\n'
            '${incident.location}\n'
            'Severity: ${incident.severity.name}\n'
            'People at risk: ${incident.peopleAtRisk}\n'
            'Units assigned: ${incident.unitsAssigned}\n'
            'Link quality: ${(incident.signalQuality * 100).round()}%';
        await Clipboard.setData(ClipboardData(text: brief));
        if (!mounted) return;
        _showMessage('Incident brief copied.');
        return;
      case _IncidentMenuAction.toggleAcknowledgement:
        setState(() => _acknowledged = !_acknowledged);
        _showMessage(
          _acknowledged
              ? 'Incident acknowledged for this session.'
              : 'Acknowledgement cleared.',
        );
        return;
    }
  }

  Future<void> _queueDirective() async {
    final draft = await showModalBottomSheet<FieldDirectiveDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AegisColors.surface,
      builder: (_) => FieldDirectiveSheet(incidentId: incident.id),
    );

    if (draft == null || !mounted) return;

    final now = DateTime.now().toUtc();
    final directive = _QueuedDirective(
      id: 'LOCAL-${now.microsecondsSinceEpoch.toRadixString(36).toUpperCase()}',
      draft: draft,
      createdAt: now,
    );

    setState(() => _queuedDirectives.insert(0, directive));
    _showMessage('Directive queued for this session.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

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
          PopupMenuButton<_IncidentMenuAction>(
            tooltip: 'Incident actions',
            constraints: const BoxConstraints(
              minWidth: 260,
              maxWidth: 320,
            ),
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: _IncidentMenuAction.copyId,
                child: _MenuItem(
                  icon: Icons.copy_rounded,
                  label: 'Copy incident ID',
                ),
              ),
              const PopupMenuItem(
                value: _IncidentMenuAction.copyBrief,
                child: _MenuItem(
                  icon: Icons.content_copy_rounded,
                  label: 'Copy incident brief',
                ),
              ),
              PopupMenuItem(
                value: _IncidentMenuAction.toggleAcknowledgement,
                child: _MenuItem(
                  icon: _acknowledged
                      ? Icons.undo_rounded
                      : Icons.task_alt_rounded,
                  label: _acknowledged
                      ? 'Clear acknowledgement'
                      : 'Acknowledge incident',
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              StatusPill(label: incident.severity.name, color: color),
              if (_acknowledged) ...[
                const SizedBox(width: 8),
                const StatusPill(
                  label: 'acknowledged',
                  color: AegisColors.mint,
                ),
              ],
              const Spacer(),
              Text(
                'LINK • ${(incident.signalQuality * 100).round()}%',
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
          if (_queuedDirectives.isNotEmpty) ...[
            const SizedBox(height: 6),
            const SectionHeader(title: 'Session queue'),
            const SizedBox(height: 12),
            for (final directive in _queuedDirectives) ...[
              _DirectiveCard(directive: directive),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
          ] else
            const SizedBox(height: 2),
          FilledButton.icon(
            key: const Key('open-field-directive'),
            onPressed: _queueDirective,
            style: FilledButton.styleFrom(
              backgroundColor: AegisColors.mint,
              foregroundColor: AegisColors.background,
              minimumSize: const Size.fromHeight(54),
            ),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('QUEUE FIELD DIRECTIVE'),
          ),
        ],
      ),
    );
  }
}

enum _IncidentMenuAction {
  copyId,
  copyBrief,
  toggleAcknowledgement,
}

class _QueuedDirective {
  const _QueuedDirective({
    required this.id,
    required this.draft,
    required this.createdAt,
  });

  final String id;
  final FieldDirectiveDraft draft;
  final DateTime createdAt;
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _DirectiveCard extends StatelessWidget {
  const _DirectiveCard({required this.directive});

  final _QueuedDirective directive;

  @override
  Widget build(BuildContext context) {
    final time = directive.createdAt.toUtc();
    String two(int number) => number.toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AegisColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AegisColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.outbox_outlined,
                color: AegisColors.mint,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  fieldDirectiveTypeLabel(directive.draft.type),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const StatusPill(
                label: 'session queued',
                color: AegisColors.amber,
              ),
            ],
          ),
          if (directive.draft.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              directive.draft.note,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AegisColors.textMuted,
                    height: 1.4,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            '${directive.id} • ${two(time.hour)}:${two(time.minute)}:${two(time.second)} UTC',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AegisColors.textMuted,
                ),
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
