import 'package:flutter/material.dart';

import 'data/local_storage.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(LocalStorage());
  await state.load();
  runApp(TareasHabitosApp(state: state));
}

class TareasHabitosApp extends StatelessWidget {
  const TareasHabitosApp({super.key, required this.state});

  final AppState state;

  static const _seed = Color(0xFF1E6F5C);

  ThemeData _theme(Brightness brightness) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: brightness,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, child) => MaterialApp(
          title: 'Tareas y Hábitos',
          debugShowCheckedModeBanner: false,
          themeMode: state.themeMode,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
