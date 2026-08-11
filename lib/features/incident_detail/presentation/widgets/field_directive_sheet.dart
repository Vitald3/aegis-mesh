import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../models/field_directive_draft.dart';

class FieldDirectiveSheet extends StatefulWidget {
  const FieldDirectiveSheet({required this.incidentId, super.key});

  final String incidentId;

  @override
  State<FieldDirectiveSheet> createState() => _FieldDirectiveSheetState();
}

class _FieldDirectiveSheetState extends State<FieldDirectiveSheet> {
  FieldDirectiveType _type = FieldDirectiveType.dispatch;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(
      FieldDirectiveDraft(
        type: _type,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FIELD DIRECTIVE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AegisColors.mint,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              'Queue action for ${widget.incidentId}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Directives in this public build are kept in the current app session. A durable outbox and transport adapter are separate infrastructure milestones.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AegisColors.textMuted,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 20),
            for (final type in FieldDirectiveType.values) ...[
              _DirectiveOption(
                type: type,
                selected: _type == type,
                onTap: () => setState(() => _type = type),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              maxLines: 3,
              maxLength: 180,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Operator note',
                hintText: 'Optional context for field teams',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('queue-field-directive'),
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AegisColors.mint,
                foregroundColor: AegisColors.background,
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.outbox_outlined),
              label: const Text('QUEUE DIRECTIVE'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectiveOption extends StatelessWidget {
  const _DirectiveOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final FieldDirectiveType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final metadata = _metadata(type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AegisColors.mint.withValues(alpha: .08)
                : AegisColors.surfaceHigh,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AegisColors.mint : AegisColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(metadata.icon, color: AegisColors.mint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metadata.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      metadata.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AegisColors.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AegisColors.mint,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

({IconData icon, String title, String description}) _metadata(
  FieldDirectiveType type,
) {
  return switch (type) {
    FieldDirectiveType.evacuate => (
        icon: Icons.route_outlined,
        title: 'Evacuate corridor',
        description: 'Stage an evacuation instruction for the affected sector.',
      ),
    FieldDirectiveType.dispatch => (
        icon: Icons.emergency_share_outlined,
        title: 'Dispatch response units',
        description: 'Stage additional field resources for assignment.',
      ),
    FieldDirectiveType.isolate => (
        icon: Icons.power_settings_new_rounded,
        title: 'Isolate infrastructure',
        description: 'Stage isolation of an affected infrastructure segment.',
      ),
    FieldDirectiveType.requestTelemetry => (
        icon: Icons.sensors_rounded,
        title: 'Request telemetry',
        description: 'Stage a request for a fresh field telemetry packet.',
      ),
  };
}

String fieldDirectiveTypeLabel(FieldDirectiveType type) => switch (type) {
      FieldDirectiveType.evacuate => 'Evacuate corridor',
      FieldDirectiveType.dispatch => 'Dispatch response units',
      FieldDirectiveType.isolate => 'Isolate infrastructure',
      FieldDirectiveType.requestTelemetry => 'Request telemetry',
    };
