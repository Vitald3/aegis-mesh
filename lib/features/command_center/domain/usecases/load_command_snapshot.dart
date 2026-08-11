import '../../../../core/result/result.dart';
import '../entities/command_snapshot.dart';
import '../repositories/command_repository.dart';

class LoadCommandSnapshot {
  const LoadCommandSnapshot(this._repository);
  final CommandRepository _repository;

  Future<Result<CommandSnapshot>> call({bool forceRefresh = false}) {
    return forceRefresh
        ? _repository.refreshSnapshot()
        : _repository.loadSnapshot();
  }
}
