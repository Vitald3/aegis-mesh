import 'package:flutter/foundation.dart';

import '../../domain/entities/command_snapshot.dart';
import '../../domain/usecases/load_command_snapshot.dart';

enum CommandCenterStatus { idle, loading, ready, failure }

@immutable
class CommandCenterState {
  const CommandCenterState({
    this.status = CommandCenterStatus.idle,
    this.snapshot,
    this.error,
  });

  final CommandCenterStatus status;
  final CommandSnapshot? snapshot;
  final Object? error;

  bool get isInitialLoading =>
      status == CommandCenterStatus.loading && snapshot == null;
}

class CommandCenterController extends ChangeNotifier {
  CommandCenterController(this._loadSnapshot);

  final LoadCommandSnapshot _loadSnapshot;
  CommandCenterState _state = const CommandCenterState();

  CommandCenterState get state => _state;

  Future<void> load({bool refresh = false}) async {
    _emit(
      CommandCenterState(
        status: CommandCenterStatus.loading,
        snapshot: _state.snapshot,
      ),
    );

    final result = await _loadSnapshot(forceRefresh: refresh);
    result.fold(
      onSuccess: (snapshot) {
        _emit(
          CommandCenterState(
            status: CommandCenterStatus.ready,
            snapshot: snapshot,
          ),
        );
      },
      onFailure: (error) {
        _emit(
          CommandCenterState(
            status: CommandCenterStatus.failure,
            snapshot: _state.snapshot,
            error: error,
          ),
        );
      },
    );
  }

  void _emit(CommandCenterState nextState) {
    _state = nextState;
    notifyListeners();
  }
}
