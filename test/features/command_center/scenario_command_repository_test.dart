import 'package:aegis_mesh/features/command_center/data/repositories/scenario_command_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScenarioCommandRepository', () {
    final instant = DateTime.utc(2026, 8, 11, 10, 30);

    test('uses the injected clock for refreshed snapshots', () async {
      final repository = ScenarioCommandRepository(
        clock: () => instant,
        latency: Duration.zero,
      );

      final result = await repository.refreshSnapshot();

      result.fold(
        onSuccess: (snapshot) {
          expect(snapshot.lastSync, instant);
          expect(snapshot.incidents.first.updatedAt,
              instant.subtract(const Duration(minutes: 2)));
        },
        onFailure: (error) => throw error,
      );
    });

    test('returns the cached snapshot until a forced refresh occurs', () async {
      var now = instant;
      final repository = ScenarioCommandRepository(
        clock: () => now,
        latency: Duration.zero,
      );

      final first = await repository.loadSnapshot();
      now = now.add(const Duration(minutes: 5));
      final cached = await repository.loadSnapshot();
      final refreshed = await repository.refreshSnapshot();

      final firstSnapshot = first.fold(
        onSuccess: (value) => value,
        onFailure: (error) => throw error,
      );
      final cachedSnapshot = cached.fold(
        onSuccess: (value) => value,
        onFailure: (error) => throw error,
      );
      final refreshedSnapshot = refreshed.fold(
        onSuccess: (value) => value,
        onFailure: (error) => throw error,
      );

      expect(cachedSnapshot, same(firstSnapshot));
      expect(refreshedSnapshot.lastSync, now);
      expect(refreshedSnapshot, isNot(same(firstSnapshot)));
    });
  });
}
