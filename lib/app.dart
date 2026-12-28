import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/theme/theme.dart';
import 'ui/views/views.dart';

class App extends ConsumerWidget {
  const App({super.key});

  static const Locale _locale = Locale('es', 'CO');

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Auto Log - Mi Nave',
    theme: appTheme,
    darkTheme: appDarkTheme,
    // La app solo está en español: el idioma se fija para que los textos de
    // Material (date picker, tooltips) no dependan del teléfono.
    locale: _locale,
    supportedLocales: const <Locale>[_locale],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const AuthGate(),
  );
}
