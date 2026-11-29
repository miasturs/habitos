import 'package:flutter/material.dart';

import '../state/app_state.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  static const appVersion = '1.0.0 (1)';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.person, size: 44, color: scheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Usuario demo',
                style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _StatCard(
                label: 'Tareas hechas',
                value: '${state.completedTasks}/${state.tasks.length}',
              ),
              const SizedBox(width: 8),
              _StatCard(label: 'Hábitos', value: '${state.habits.length}'),
              const SizedBox(width: 8),
              _StatCard(label: 'Mejor racha', value: '${state.bestStreak}'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Apariencia', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('Sistema')),
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Claro')),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Oscuro')),
            ],
            selected: {state.themeMode},
            onSelectionChanged: (s) => state.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Privacidad'),
            subtitle: Text(
                'Tus datos se guardan solo en este dispositivo. No usamos cuentas, anuncios ni rastreo.'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versión'),
            subtitle: Text(appVersion),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
