import 'package:aegis_mesh/app/aegis_app.dart';
import 'package:aegis_mesh/core/di/app_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'boots into mission control and opens the command center',
    (tester) async {
      await tester.pumpWidget(
        const AppScope(
          child: AegisApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify the application shell boots successfully.
      expect(find.text('AEGIS / MESH'), findsOneWidget);
      expect(find.text('DECISIONS\nBEFORE SIGNAL.'), findsOneWidget);

      // Enter the operational workspace.
      final launchButton = find.byIcon(Icons.arrow_outward_rounded);

      expect(launchButton, findsOneWidget);

      await tester.tap(launchButton);
      await tester.pumpAndSettle();

      // Verify navigation completed and the command center rendered.
      expect(find.text('COMMAND CENTER'), findsOneWidget);
      expect(find.text('Operational picture'), findsOneWidget);

      // No unhandled framework exception should occur during boot/navigation.
      expect(tester.takeException(), isNull);
    },
  );
}
