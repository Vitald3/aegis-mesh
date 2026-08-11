import '../../../../core/result/result.dart';
import '../../domain/entities/command_snapshot.dart';
import '../../domain/entities/incident.dart';
import '../../domain/repositories/command_repository.dart';

typedef Clock = DateTime Function();

/// Local scenario adapter used until a persistent/network-backed repository is
/// introduced. The clock and latency are injectable so cache and refresh
/// behavior remain deterministic in tests.
class ScenarioCommandRepository implements CommandRepository {
  ScenarioCommandRepository({
    Clock? clock,
    this.latency = const Duration(milliseconds: 420),
  }) : _clock = clock ?? DateTime.now;

  final Clock _clock;
  final Duration latency;
  CommandSnapshot? _cache;

  @override
  Future<Result<CommandSnapshot>> loadSnapshot() async {
    if (_cache case final cached?) {
      return Success(cached);
    }
    return refreshSnapshot();
  }

  @override
  Future<Result<CommandSnapshot>> refreshSnapshot() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    final now = _clock().toUtc();
    final snapshot = _buildSnapshot(now);
    _cache = snapshot;
    return Success(snapshot);
  }

  CommandSnapshot _buildSnapshot(DateTime now) {
    return CommandSnapshot(
      respondersOnline: 186,
      meshNodes: 47,
      populationCovered: 12840,
      lastSync: now,
      incidents: [
        Incident(
          id: 'WF-042',
          title: 'North Ridge Fireline',
          location: 'Sector N-12',
          kind: IncidentKind.wildfire,
          severity: IncidentSeverity.critical,
          peopleAtRisk: 1280,
          unitsAssigned: 14,
          signalQuality: .86,
          updatedAt: now.subtract(const Duration(minutes: 2)),
          latitudeFactor: .23,
          longitudeFactor: .31,
        ),
        Incident(
          id: 'GRID-18',
          title: 'Substation Cascade',
          location: 'Industrial Belt',
          kind: IncidentKind.gridFailure,
          severity: IncidentSeverity.elevated,
          peopleAtRisk: 4300,
          unitsAssigned: 8,
          signalQuality: .71,
          updatedAt: now.subtract(const Duration(minutes: 7)),
          latitudeFactor: .69,
          longitudeFactor: .42,
        ),
        Incident(
          id: 'MED-09',
          title: 'Field Triage Overflow',
          location: 'Harbor East',
          kind: IncidentKind.medical,
          severity: IncidentSeverity.elevated,
          peopleAtRisk: 340,
          unitsAssigned: 6,
          signalQuality: .93,
          updatedAt: now.subtract(const Duration(minutes: 11)),
          latitudeFactor: .57,
          longitudeFactor: .74,
        ),
        Incident(
          id: 'FL-031',
          title: 'Levee Pressure Anomaly',
          location: 'South Channel',
          kind: IncidentKind.flood,
          severity: IncidentSeverity.stable,
          peopleAtRisk: 870,
          unitsAssigned: 4,
          signalQuality: .64,
          updatedAt: now.subtract(const Duration(minutes: 18)),
          latitudeFactor: .38,
          longitudeFactor: .67,
        ),
      ],
    );
  }
}
