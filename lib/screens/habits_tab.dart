import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/app_state.dart';

class HabitsTab extends StatelessWidget {
  const HabitsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final habits = state.habits;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis hábitos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo hábito'),
      ),
      body: habits.isEmpty
          ? const Center(child: Text('Aún no tienes hábitos. ¡Crea el primero!'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: habits.length,
              itemBuilder: (context, i) => _HabitCard(habit: habits[i]),
            ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) {
    final state = AppScope.of(context);
    final controller = TextEditingController();
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nuevo hábito'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nombre del hábito',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              state.addHabit(name);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit});

  final Habit habit;

  static const _weekdayLetters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final doneToday = habit.isDoneOn(today);
    final streak = habit.streak(today);

    final last7 = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => state.removeHabit(habit.id),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(habit.name,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Icon(Icons.local_fire_department,
                      color: streak > 0 ? scheme.tertiary : scheme.outline),
                  const SizedBox(width: 4),
                  Text('$streak ${streak == 1 ? 'día' : 'días'}'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final day in last7)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Column(
                        children: [
                          Text(_weekdayLetters[day.weekday - 1],
                              style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 4),
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: habit.isDoneOn(day)
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: () => state.toggleHabitToday(habit.id),
                    icon: Icon(doneToday ? Icons.undo : Icons.check),
                    label: Text(doneToday ? 'Deshacer' : 'Hoy'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
