import '../../../../core/result/result.dart';
import '../entities/command_snapshot.dart';

abstract interface class CommandRepository {
  Future<Result<CommandSnapshot>> loadSnapshot();
  Future<Result<CommandSnapshot>> refreshSnapshot();
}
