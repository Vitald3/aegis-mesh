import 'package:aegis_mesh/features/command_center/domain/entities/incident.dart';
import 'package:aegis_mesh/features/incident_detail/presentation/pages/incident_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final incident = Incident(
    id: 'WF-042',
    title: 'North Ridge Fireline',
    location: 'Sector N-12',
    kind: IncidentKind.wildfire,
    severity: IncidentSeverity.critical,
    peopleAtRisk: 1280,
    unitsAssigned: 14,
    signalQuality: .86,
    updatedAt: DateTime.utc(2026, 8, 11),
    latitudeFactor: .23,
    longitudeFactor: .31,
  );

  testWidgets('queues a field directive in the current session',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: IncidentDetailPage(incident: incident)),
    );

    final openDirective = find.byKey(const Key('open-field-directive'));
    await tester.scrollUntilVisible(
      openDirective,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(openDirective);
    await tester.pumpAndSettle();

    expect(find.text('Queue action for WF-042'), findsOneWidget);

    final queueDirective = find.byKey(const Key('queue-field-directive'));
    await tester.ensureVisible(queueDirective);
    await tester.tap(queueDirective);
    await tester.pumpAndSettle();

    expect(find.text('SESSION QUEUE'), findsOneWidget);
    expect(find.text('Dispatch response units'), findsOneWidget);
    expect(find.text('SESSION QUEUED'), findsOneWidget);
  });

  testWidgets('acknowledges an incident from the action menu', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: IncidentDetailPage(incident: incident)),
    );

    await tester.tap(find.byTooltip('Incident actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acknowledge incident'));
    await tester.pumpAndSettle();

    expect(find.text('ACKNOWLEDGED'), findsOneWidget);
  });
}
