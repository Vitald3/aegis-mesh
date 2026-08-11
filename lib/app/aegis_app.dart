import 'package:flutter/material.dart';

import '../core/theme/aegis_theme.dart';
import '../features/mission_control/presentation/pages/mission_control_page.dart';

class AegisApp extends StatelessWidget {
  const AegisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AEGIS Mesh',
      theme: AegisTheme.dark(),
      home: const MissionControlPage(),
    );
  }
}
