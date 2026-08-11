import 'package:flutter/material.dart';

import '../../../../core/di/app_scope.dart';
import '../../../../core/theme/aegis_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../controllers/command_center_controller.dart';
import '../widgets/incident_card.dart';
import '../widgets/mesh_map.dart';
import '../widgets/metric_card.dart';

class CommandCenterPage extends StatefulWidget {
  const CommandCenterPage({super.key});

  @override
  State<CommandCenterPage> createState() => _CommandCenterPageState();
}

class _CommandCenterPageState extends State<CommandCenterPage> {
  CommandCenterController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= AppScope.createCommandCenterController(context)..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final state = controller.state;

            if (state.isInitialLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final snapshot = state.snapshot;
            if (snapshot == null) {
              return _FailureState(onRetry: controller.load);
            }

            return RefreshIndicator(
              onRefresh: () => controller.load(refresh: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: _Header(
                        onRefresh: () {
                          controller.load(refresh: true);
                        },
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: MeshMap(incidents: snapshot.incidents),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              value: '${snapshot.criticalCount}',
                              label: 'Critical',
                              icon: Icons.warning_amber_rounded,
                              emphasis: AegisColors.danger,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MetricCard(
                              value: '${snapshot.respondersOnline}',
                              label: 'Responders',
                              icon: Icons.groups_2_outlined,
                              emphasis: AegisColors.mint,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MetricCard(
                              value: '${snapshot.meshNodes}',
                              label: 'Mesh nodes',
                              icon: Icons.hub_outlined,
                              emphasis: AegisColors.cyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 26, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(title: 'Active incidents'),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    sliver: SliverList.separated(
                      itemCount: snapshot.incidents.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return IncidentCard(
                          incident: snapshot.incidents[index],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'COMMAND CENTER',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AegisColors.mint,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                'Operational picture',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onRefresh,
          icon: const Icon(Icons.sync_rounded),
        ),
        const SizedBox(width: 6),
        const CircleAvatar(
          radius: 19,
          backgroundColor: AegisColors.surfaceHigh,
          child: Text('AC'),
        ),
      ],
    );
  }
}

class _FailureState extends StatelessWidget {
  const _FailureState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 42,
            color: AegisColors.textMuted,
          ),
          const SizedBox(height: 14),
          const Text('Unable to assemble operational picture.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
