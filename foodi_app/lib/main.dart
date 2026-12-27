import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(FoodiApp(state: AppState()..start()));
}

class FoodiApp extends StatelessWidget {
  const FoodiApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
        state: state,
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => MaterialApp(
            // La clé vide la pile de navigation à la connexion / déconnexion.
            key: ValueKey(state.user?.id),
            title: 'FOODI',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: state.starting
                ? const Scaffold(body: Center(child: CircularProgressIndicator()))
                : state.startupError != null
                    ? Scaffold(
                        body: Column(children: [
                        Expanded(child: Message(state.startupError!, onRetry: state.start)),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: TextButton(
                              onPressed: state.logout, child: const Text('Se déconnecter')),
                        ),
                      ]))
                    : state.user == null
                        ? const AuthScreen()
                        : const Shell(),
          ),
        ),
      );
}
