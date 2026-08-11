import 'package:flutter/material.dart';

import '../../../../core/di/app_scope.dart';
import '../../../../core/theme/aegis_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../incident_detail/presentation/pages/incident_detail_page.dart';
import '../../domain/entities/incident.dart';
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
  IncidentSeverity? _severityFilter;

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

  Future<void> _refresh() async {
    final controller = _controller;
    if (controller == null ||
        controller.state.status == CommandCenterStatus.loading) {
      return;
    }

    await controller.load(refresh: true);
    if (!mounted) return;

    final succeeded = controller.state.status == CommandCenterStatus.ready;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            succeeded
                ? 'Operational picture refreshed.'
                : 'Refresh failed. Last known snapshot retained.',
          ),
        ),
      );
  }

  void _openIncident(Incident incident) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IncidentDetailPage(incident: incident),
      ),
    );
  }

  void _toggleCriticalFilter() {
    setState(() {
      _severityFilter = _severityFilter == IncidentSeverity.critical
          ? null
          : IncidentSeverity.critical;
    });
  }

  Future<void> _showRespondersSheet({
    required int respondersOnline,
    required List<Incident> incidents,
  }) {
    final assignedUnits = incidents.fold<int>(
      0,
      (total, incident) => total + incident.unitsAssigned,
    );

    return _showInfoSheet(
      title: 'Response network',
      icon: Icons.groups_2_outlined,
      accent: AegisColors.mint,
      rows: [
        ('Responders online', '$respondersOnline'),
        ('Units assigned', '$assignedUnits'),
        ('Active incidents', '${incidents.length}'),
      ],
      note:
          'Responder counts come from the current operational snapshot. Personnel detail is intentionally outside this prototype boundary.',
    );
  }

  Future<void> _showMeshSheet({
    required int meshNodes,
    required List<Incident> incidents,
  }) {
    final averageSignal = incidents.isEmpty
        ? 0
        : (incidents
                    .map((incident) => incident.signalQuality)
                    .reduce((a, b) => a + b) /
                incidents.length *
                100)
            .round();

    return _showInfoSheet(
      title: 'Mesh health',
      icon: Icons.hub_outlined,
      accent: AegisColors.cyan,
      rows: [
        ('Available nodes', '$meshNodes'),
        ('Incident links', '${incidents.length}'),
        ('Average link quality', '$averageSignal%'),
      ],
      note:
          'The current adapter is deterministic and session-backed. Durable local storage and transport reconciliation remain separate infrastructure milestones.',
    );
  }

  Future<void> _showOperatorSheet() {
    return _showInfoSheet(
      title: 'Operator session',
      icon: Icons.person_outline_rounded,
      accent: AegisColors.mint,
      rows: const [
        ('Callsign', 'AC'),
        ('Mode', 'Local session'),
        ('Transport', 'Not connected'),
      ],
      note:
          'This public build does not contain authentication or identity services. The operator panel exposes the current runtime boundary instead of simulating a backend session.',
    );
  }

  Future<void> _showInfoSheet({
    required String title,
    required IconData icon,
    required Color accent,
    required List<(String, String)> rows,
    required String note,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AegisColors.surface,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              for (final row in rows) ...[
                _InfoRow(label: row.$1, value: row.$2),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 6),
              Text(
                note,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AegisColors.textMuted,
                      height: 1.5,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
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

            final filteredIncidents = _severityFilter == null
                ? snapshot.incidents
                : snapshot.incidents
                    .where((incident) => incident.severity == _severityFilter)
                    .toList(growable: false);
            final isRefreshing = state.status == CommandCenterStatus.loading;

            return RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: _Header(
                        lastSync: snapshot.lastSync,
                        isRefreshing: isRefreshing,
                        onRefresh: _refresh,
                        onOperatorTap: _showOperatorSheet,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: MeshMap(
                        incidents: snapshot.incidents,
                        onIncidentTap: _openIncident,
                      ),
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
                              selected:
                                  _severityFilter == IncidentSeverity.critical,
                              onTap: _toggleCriticalFilter,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MetricCard(
                              value: '${snapshot.respondersOnline}',
                              label: 'Responders',
                              icon: Icons.groups_2_outlined,
                              emphasis: AegisColors.mint,
                              onTap: () => _showRespondersSheet(
                                respondersOnline: snapshot.respondersOnline,
                                incidents: snapshot.incidents,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MetricCard(
                              value: '${snapshot.meshNodes}',
                              label: 'Mesh nodes',
                              icon: Icons.hub_outlined,
                              emphasis: AegisColors.cyan,
                              onTap: () => _showMeshSheet(
                                meshNodes: snapshot.meshNodes,
                                incidents: snapshot.incidents,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: _severityFilter == IncidentSeverity.critical
                            ? 'Critical incidents'
                            : 'Active incidents',
                        trailing: _severityFilter == null
                            ? null
                            : TextButton(
                                onPressed: () => setState(
                                  () => _severityFilter = null,
                                ),
                                child: const Text('CLEAR'),
                              ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    sliver: filteredIncidents.isEmpty
                        ? const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(
                                child: Text('No incidents match this filter.'),
                              ),
                            ),
                          )
                        : SliverList.separated(
                            itemCount: filteredIncidents.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              return IncidentCard(
                                incident: filteredIncidents[index],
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
  const _Header({
    required this.lastSync,
    required this.isRefreshing,
    required this.onRefresh,
    required this.onOperatorTap,
  });

  final DateTime lastSync;
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final VoidCallback onOperatorTap;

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
              const SizedBox(height: 4),
              Text(
                'Snapshot ${_formatUtc(lastSync)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AegisColors.textMuted,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh operational picture',
          onPressed: isRefreshing ? null : onRefresh,
          icon: isRefreshing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync_rounded),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Operator session',
          child: InkWell(
            onTap: onOperatorTap,
            customBorder: const CircleBorder(),
            child: const CircleAvatar(
              radius: 19,
              backgroundColor: AegisColors.surfaceHigh,
              child: Text('AC'),
            ),
          ),
        ),
      ],
    );
  }

  static String _formatUtc(DateTime value) {
    final utc = value.toUtc();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)} UTC';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AegisColors.textMuted,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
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
