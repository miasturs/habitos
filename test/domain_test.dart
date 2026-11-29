import 'package:flutter_test/flutter_test.dart';
import 'package:tareas_habitos/models/habit.dart';
import 'package:tareas_habitos/models/task.dart';

void main() {
  test('Task se serializa y deserializa sin perder datos', () {
    final task = Task(
      id: '1',
      title: 'Probar',
      dueDate: DateTime(2026, 12, 1),
      priority: 2,
      done: true,
    );
    final copy = Task.fromJson(task.toJson());
    expect(copy.title, 'Probar');
    expect(copy.priority, 2);
    expect(copy.done, isTrue);
    expect(copy.dueDate, DateTime(2026, 12, 1));
  });

  test('La racha cuenta días consecutivos hasta hoy', () {
    final today = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h',
      name: 'Agua',
      completedDates: [
        dateKey(DateTime(2026, 11, 28)),
        dateKey(DateTime(2026, 11, 27)),
        dateKey(DateTime(2026, 11, 26)),
        dateKey(DateTime(2026, 11, 24)),
      ],
    );
    expect(habit.streak(today), 3);
  });

  test('La racha se conserva si hoy aún no se marca', () {
    final today = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h',
      name: 'Agua',
      completedDates: [dateKey(DateTime(2026, 11, 27))],
    );
    expect(habit.streak(today), 1);
  });

  test('toggleOn marca y desmarca el día', () {
    const habit = Habit(id: 'h', name: 'Leer');
    final day = DateTime(2026, 11, 28);
    final marked = habit.toggleOn(day);
    expect(marked.isDoneOn(day), isTrue);
    expect(marked.toggleOn(day).isDoneOn(day), isFalse);
  });
}
