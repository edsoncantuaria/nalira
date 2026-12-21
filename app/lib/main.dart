import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'src/screens/auth.dart';
import 'src/screens/landing.dart';
import 'src/screens/shell.dart';
import 'src/store.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Uri.base.queryParameters.containsKey('semantics')) {
    SemanticsBinding.instance.ensureSemantics();
  }
  final state = AppState();
  await state.restore();
  runApp(NaliraApp(state: state));
}

Locale localeOf(String code) => switch (code) {
      'pt-BR' => const Locale('pt', 'BR'),
      'es' => const Locale('es'),
      _ => const Locale('en'),
    };

class NaliraApp extends StatelessWidget {
  const NaliraApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Nalira',
        debugShowCheckedModeBanner: false,
        theme: naliraTheme(),
        locale: localeOf(state.localeCode),
        supportedLocales: const [Locale('en'), Locale('pt', 'BR'), Locale('es')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: state.signedIn
            ? ShellScreen(state: state)
            : state.resetToken != null
                ? AuthScreen(state: state, mode: AuthMode.reset)
                : LandingScreen(state: state),
      ),
    );
  }
}
