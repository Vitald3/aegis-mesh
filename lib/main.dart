import 'package:flutter/material.dart';

import 'app/aegis_app.dart';
import 'core/di/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppScope(child: AegisApp()));
}
