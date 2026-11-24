import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/theme/theme.dart';
import 'ui/views/views.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Auto Log - Mi Nave',
    theme: appTheme,
    darkTheme: appDarkTheme,
    home: const AuthGate(),
  );
}
