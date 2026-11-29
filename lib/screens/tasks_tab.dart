import 'package:flutter/material.dart';

import '../models/task.dart';
import '../state/app_state.dart';

enum _Filter { pending, done, all }

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  _Filter _filter = _Filter.pending;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final tasks = state.tasks.where((t) {
      switch (_filter) {
        case _Filter.pending:
          return !t.done;
        case _Filter.done:
          return t.done;
        case _Filter.all:
          return true;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis tareas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<_Filter>(
              segments: const [
                ButtonSegment(value: _Filter.pending, label: Text('Pendientes')),
                ButtonSegment(value: _Filter.done, label: Text('Hechas')),
                ButtonSegment(value: _Filter.all, label: Text('Todas')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No hay tareas en esta vista'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: tasks.length,
                    itemBuilder: (context, i) => _TaskTile(task: tasks[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSheet(BuildContext context) {
    final state = AppScope.of(context);
    final controller = TextEditingController();
    var priority = 1;
    DateTime? due;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nueva tarea',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: '¿Qué tienes que hacer?',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Baja')),
                  ButtonSegment(value: 1, label: Text('Media')),
                  ButtonSegment(value: 2, label: Text('Alta')),
                ],
                selected: {priority},
                onSelectionChanged: (s) =>
                    setSheetState(() => priority = s.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text(due == null
                        ? 'Fecha límite'
                        : _formatDate(due!)),
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: due ?? now,
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (picked != null) {
                        setSheetState(() => due = picked);
                      }
                    },
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      final title = controller.text.trim();
                      if (title.isEmpty) return;
                      state.addTask(title, dueDate: due, priority: priority);
                      Navigator.of(sheetContext).pop();
                    },
                    child: const Text('Guardar'),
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

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});

  final Task task;

  static const _priorityLabels = ['Baja', 'Media', 'Alta'];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final priorityColor = [
      scheme.outline,
      scheme.tertiary,
      scheme.error,
    ][task.priority.clamp(0, 2)];

    final subtitleParts = <String>[
      'Prioridad ${_priorityLabels[task.priority.clamp(0, 2)]}',
      if (task.dueDate != null) 'Vence ${_formatDate(task.dueDate!)}',
    ];

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        state.removeTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tarea eliminada')),
        );
      },
      child: ListTile(
        leading: Checkbox(
          value: task.done,
          onChanged: (_) => state.toggleTask(task.id),
        ),
        title: Text(
          task.title,
          style: task.done
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(subtitleParts.join(' · ')),
        trailing: Icon(Icons.flag, color: priorityColor),
        onTap: () => state.toggleTask(task.id),
      ),
    );
  }
}
