import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../../domain/entities/incident.dart';

class MeshMap extends StatelessWidget {
  const MeshMap({
    required this.incidents,
    this.onIncidentTap,
    super.key,
  });

  final List<Incident> incidents;
  final ValueChanged<Incident>? onIncidentTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.42,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF0A1513),
            border: Border.all(color: AegisColors.border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _TopologyPainter(incidents)),
                  const Positioned(
                    left: 16,
                    top: 16,
                    child: _MapBadge(
                      icon: Icons.sensors_rounded,
                      label: 'LIVE MESH',
                    ),
                  ),
                  const Positioned(
                    right: 16,
                    bottom: 16,
                    child: _MapBadge(
                      icon: Icons.offline_bolt_outlined,
                      label: 'OFFLINE READY',
                    ),
                  ),
                  if (onIncidentTap != null)
                    for (final incident in incidents)
                      Positioned(
                        left:
                            constraints.maxWidth * incident.latitudeFactor - 22,
                        top: constraints.maxHeight * incident.longitudeFactor -
                            22,
                        width: 44,
                        height: 44,
                        child: Semantics(
                          button: true,
                          label: 'Open ${incident.title}',
                          child: Tooltip(
                            message: '${incident.id} • ${incident.title}',
                            child: InkResponse(
                              radius: 22,
                              onTap: () => onIncidentTap!(incident),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AegisColors.background.withValues(alpha: .76),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AegisColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AegisColors.mint),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _TopologyPainter extends CustomPainter {
  _TopologyPainter(this.incidents);

  final List<Incident> incidents;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AegisColors.border.withValues(alpha: .45)
      ..strokeWidth = .7;

    for (double x = 0; x <= size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y <= size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final route = Paint()
      ..color = AegisColors.cyan.withValues(alpha: .23)
      ..strokeWidth = 1.2;
    final center = Offset(size.width * .49, size.height * .52);

    for (final incident in incidents) {
      final point = Offset(
        size.width * incident.latitudeFactor,
        size.height * incident.longitudeFactor,
      );
      canvas.drawLine(center, point, route);
    }

    canvas.drawCircle(center, 5, Paint()..color = AegisColors.mint);
    canvas.drawCircle(
      center,
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AegisColors.mint.withValues(alpha: .35),
    );

    for (final incident in incidents) {
      final point = Offset(
        size.width * incident.latitudeFactor,
        size.height * incident.longitudeFactor,
      );
      final color = switch (incident.severity) {
        IncidentSeverity.critical => AegisColors.danger,
        IncidentSeverity.elevated => AegisColors.amber,
        IncidentSeverity.stable => AegisColors.cyan,
      };

      canvas.drawCircle(point, 5, Paint()..color = color);
      canvas.drawCircle(
        point,
        11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withValues(alpha: .35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TopologyPainter oldDelegate) {
    return oldDelegate.incidents != incidents;
  }
}
