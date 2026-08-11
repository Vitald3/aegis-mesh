import 'incident.dart';

class CommandSnapshot {
  const CommandSnapshot({
    required this.incidents,
    required this.respondersOnline,
    required this.meshNodes,
    required this.populationCovered,
    required this.lastSync,
  });

  final List<Incident> incidents;
  final int respondersOnline;
  final int meshNodes;
  final int populationCovered;
  final DateTime lastSync;

  int get criticalCount => incidents
      .where((incident) => incident.severity == IncidentSeverity.critical)
      .length;
}
