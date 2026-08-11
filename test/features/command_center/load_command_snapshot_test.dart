import 'package:aegis_mesh/core/result/result.dart';
import 'package:aegis_mesh/features/command_center/domain/entities/command_snapshot.dart';
import 'package:aegis_mesh/features/command_center/domain/repositories/command_repository.dart';
import 'package:aegis_mesh/features/command_center/domain/usecases/load_command_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('delegates cached reads to the repository', () async {
    final repository = _FakeRepository();
    final useCase = LoadCommandSnapshot(repository);

    await useCase();

    expect(repository.loadCalls, 1);
    expect(repository.refreshCalls, 0);
  });

  test('delegates forced refreshes to the repository', () async {
    final repository = _FakeRepository();
    final useCase = LoadCommandSnapshot(repository);

    await useCase(forceRefresh: true);

    expect(repository.loadCalls, 0);
    expect(repository.refreshCalls, 1);
  });
}

class _FakeRepository implements CommandRepository {
  int loadCalls = 0;
  int refreshCalls = 0;

  final snapshot = CommandSnapshot(
    incidents: const [],
    respondersOnline: 1,
    meshNodes: 1,
    populationCovered: 1,
    lastSync: DateTime.utc(2026),
  );

  @override
  Future<Result<CommandSnapshot>> loadSnapshot() async {
    loadCalls++;
    return Success(snapshot);
  }

  @override
  Future<Result<CommandSnapshot>> refreshSnapshot() async {
    refreshCalls++;
    return Success(snapshot);
  }
}
