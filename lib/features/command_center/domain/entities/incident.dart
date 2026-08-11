enum IncidentSeverity { critical, elevated, stable }

enum IncidentKind { wildfire, gridFailure, flood, medical, infrastructure }

class Incident {
  const Incident({
    required this.id,
    required this.title,
    required this.location,
    required this.kind,
    required this.severity,
    required this.peopleAtRisk,
    required this.unitsAssigned,
    required this.signalQuality,
    required this.updatedAt,
    required this.latitudeFactor,
    required this.longitudeFactor,
  });

  final String id;
  final String title;
  final String location;
  final IncidentKind kind;
  final IncidentSeverity severity;
  final int peopleAtRisk;
  final int unitsAssigned;
  final double signalQuality;
  final DateTime updatedAt;
  final double latitudeFactor;
  final double longitudeFactor;
}
