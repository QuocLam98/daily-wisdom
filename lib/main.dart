import 'package:flutter/material.dart';

import 'ui/app.dart';
import 'ui/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.bootstrap();
  runApp(DailyWisdomApp(state: state));
}
