import 'package:flutter/material.dart';

import '../../features/command_center/data/repositories/scenario_command_repository.dart';
import '../../features/command_center/domain/repositories/command_repository.dart';
import '../../features/command_center/domain/usecases/load_command_snapshot.dart';
import '../../features/command_center/presentation/controllers/command_center_controller.dart';

class AppDependencies {
  AppDependencies._({required this.commandRepository});

  factory AppDependencies.bootstrap() {
    return AppDependencies._(
      commandRepository: ScenarioCommandRepository(),
    );
  }

  final CommandRepository commandRepository;
}

class AppScope extends StatefulWidget {
  const AppScope({required this.child, super.key});

  final Widget child;

  static AppDependencies of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_DependenciesScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.dependencies;
  }

  static CommandCenterController createCommandCenterController(
    BuildContext context,
  ) {
    final dependencies = of(context);
    return CommandCenterController(
      LoadCommandSnapshot(dependencies.commandRepository),
    );
  }

  @override
  State<AppScope> createState() => _AppScopeState();
}

class _AppScopeState extends State<AppScope> {
  late final AppDependencies dependencies;

  @override
  void initState() {
    super.initState();
    dependencies = AppDependencies.bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return _DependenciesScope(
      dependencies: dependencies,
      child: widget.child,
    );
  }
}

class _DependenciesScope extends InheritedWidget {
  const _DependenciesScope({
    required this.dependencies,
    required super.child,
  });

  final AppDependencies dependencies;

  @override
  bool updateShouldNotify(_DependenciesScope oldWidget) => false;
}
