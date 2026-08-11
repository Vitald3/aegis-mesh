import 'package:aegis_mesh/core/result/result.dart';
import 'package:aegis_mesh/features/command_center/domain/entities/command_snapshot.dart';
import 'package:aegis_mesh/features/command_center/domain/repositories/command_repository.dart';
import 'package:aegis_mesh/features/command_center/domain/usecases/load_command_snapshot.dart';
import 'package:aegis_mesh/features/command_center/presentation/controllers/command_center_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CommandCenterController', () {
    test('moves from idle to ready after a successful load', () async {
      final repository = _Repository();
      final controller =
          CommandCenterController(LoadCommandSnapshot(repository));

      expect(controller.state.status, CommandCenterStatus.idle);

      await controller.load();

      expect(controller.state.status, CommandCenterStatus.ready);
      expect(controller.state.snapshot, same(repository.snapshot));
      expect(controller.state.error, isNull);
    });

    test('moves to failure when the repository returns an error', () async {
      final failure = StateError('telemetry unavailable');
      final controller = CommandCenterController(
        LoadCommandSnapshot(_Repository(failure: failure)),
      );

      await controller.load();

      expect(controller.state.status, CommandCenterStatus.failure);
      expect(controller.state.snapshot, isNull);
      expect(controller.state.error, same(failure));
    });

    test('retains the last snapshot when a refresh fails', () async {
      final repository = _Repository();
      final controller =
          CommandCenterController(LoadCommandSnapshot(repository));

      await controller.load();
      repository.failure = StateError('refresh failed');
      await controller.load(refresh: true);

      expect(controller.state.status, CommandCenterStatus.failure);
      expect(controller.state.snapshot, same(repository.snapshot));
      expect(controller.state.error, same(repository.failure));
    });
  });
}

class _Repository implements CommandRepository {
  _Repository({this.failure});

  Object? failure;

  final snapshot = CommandSnapshot(
    incidents: const [],
    respondersOnline: 184,
    meshNodes: 47,
    populationCovered: 12840,
    lastSync: DateTime.utc(2026),
  );

  @override
  Future<Result<CommandSnapshot>> loadSnapshot() async => _result();

  @override
  Future<Result<CommandSnapshot>> refreshSnapshot() async => _result();

  Result<CommandSnapshot> _result() {
    final currentFailure = failure;
    if (currentFailure != null) {
      return Failure(currentFailure);
    }
    return Success(snapshot);
  }
}
