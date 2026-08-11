import 'package:flutter/material.dart';

import '../../../../core/theme/aegis_theme.dart';
import '../../../command_center/presentation/pages/command_center_page.dart';

class MissionControlPage extends StatefulWidget {
  const MissionControlPage({super.key});

  @override
  State<MissionControlPage> createState() => _MissionControlPageState();
}

class _MissionControlPageState extends State<MissionControlPage> {
  bool _launched = false;

  @override
  Widget build(BuildContext context) {
    if (_launched) {
      return const CommandCenterPage();
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _MeshBackdrop(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandMark(),
                  const Spacer(),
                  Text(
                    'DECISIONS\nBEFORE SIGNAL.',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: .95,
                          letterSpacing: -1.8,
                        ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'An offline-first crisis intelligence mesh for teams '
                    'operating when networks, infrastructure and time are failing.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AegisColors.textMuted,
                          height: 1.55,
                        ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      const _SignalMetric(
                        value: '47',
                        label: 'MESH NODES',
                      ),
                      const SizedBox(width: 28),
                      const _SignalMetric(
                        value: '12.8K',
                        label: 'COVERED',
                      ),
                      const Spacer(),
                      IconButton.filled(
                        onPressed: () => setState(() => _launched = true),
                        style: IconButton.styleFrom(
                          backgroundColor: AegisColors.mint,
                          foregroundColor: AegisColors.background,
                          minimumSize: const Size(62, 62),
                        ),
                        icon: const Icon(
                          Icons.arrow_outward_rounded,
                          size: 28,
                        ),
                      ),
                    ],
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

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            border: Border.all(color: AegisColors.mint, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.hub_outlined,
            size: 18,
            color: AegisColors.mint,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'AEGIS / MESH',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
        ),
      ],
    );
  }
}

class _SignalMetric extends StatelessWidget {
  const _SignalMetric({required this.value, required this.label});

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
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AegisColors.textMuted,
                letterSpacing: 1.3,
              ),
        ),
      ],
    );
  }
}

class _MeshBackdrop extends StatelessWidget {
  const _MeshBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _MeshPainter());
  }
}

class _MeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AegisColors.border.withValues(alpha: .28)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final glow = Paint()..color = AegisColors.mint.withValues(alpha: .10);
    canvas.drawCircle(
      Offset(size.width * .82, size.height * .30),
      size.width * .42,
      glow,
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AegisColors.cyan.withValues(alpha: .18);

    for (final radius in [54.0, 96.0, 148.0]) {
      canvas.drawCircle(
        Offset(size.width * .78, size.height * .28),
        radius,
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
