import 'package:flutter/material.dart';

import '../data/local_storage.dart';
import '../models/habit.dart';
import '../models/task.dart';

/// ViewModel (MVVM): concentra el estado y la lógica; las pantallas solo lo
/// observan y llaman a sus métodos.
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final LocalStorage _storage;

  List<Task> _tasks = [];
  List<Habit> _habits = [];
  ThemeMode _themeMode = ThemeMode.system;

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Habit> get habits => List.unmodifiable(_habits);
  ThemeMode get themeMode => _themeMode;

  int get completedTasks => _tasks.where((t) => t.done).length;
  int get bestStreak {
    final today = DateTime.now();
    var best = 0;
    for (final h in _habits) {
      final s = h.streak(today);
      if (s > best) best = s;
    }
    return best;
  }

  Future<void> load() async {
    _themeMode = await _storage.loadThemeMode();
    if (await _storage.isFirstRun()) {
      final today = DateTime.now();
      _tasks = [
        Task(
          id: 'demo-t1',
          title: 'Entregar reporte de la Unidad IV',
          dueDate: DateTime(today.year, today.month, today.day + 2),
          priority: 2,
        ),
        const Task(id: 'demo-t2', title: 'Probar la app con 2 testers'),
        const Task(
            id: 'demo-t3', title: 'Revisar la lista de políticas', done: true),
      ];
      _habits = [
        const Habit(id: 'demo-h1', name: 'Beber 2 litros de agua'),
        const Habit(id: 'demo-h2', name: 'Estudiar 30 minutos'),
      ];
      await _storage.saveTasks(_tasks);
      await _storage.saveHabits(_habits);
      await _storage.markSeeded();
    } else {
      _tasks = await _storage.loadTasks();
      _habits = await _storage.loadHabits();
    }
    notifyListeners();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ---- Tareas ----
  Future<void> addTask(String title,
      {DateTime? dueDate, int priority = 1}) async {
    _tasks = [
      Task(id: _newId(), title: title, dueDate: dueDate, priority: priority),
      ..._tasks,
    ];
    notifyListeners();
    await _storage.saveTasks(_tasks);
  }

  Future<void> toggleTask(String id) async {
    _tasks = [
      for (final t in _tasks) t.id == id ? t.copyWith(done: !t.done) : t,
    ];
    notifyListeners();
    await _storage.saveTasks(_tasks);
  }

  Future<void> removeTask(String id) async {
    _tasks = _tasks.where((t) => t.id != id).toList();
    notifyListeners();
    await _storage.saveTasks(_tasks);
  }

  // ---- Hábitos ----
  Future<void> addHabit(String name) async {
    _habits = [..._habits, Habit(id: _newId(), name: name)];
    notifyListeners();
    await _storage.saveHabits(_habits);
  }

  Future<void> toggleHabitToday(String id) async {
    final today = DateTime.now();
    _habits = [
      for (final h in _habits) h.id == id ? h.toggleOn(today) : h,
    ];
    notifyListeners();
    await _storage.saveHabits(_habits);
  }

  Future<void> removeHabit(String id) async {
    _habits = _habits.where((h) => h.id != id).toList();
    notifyListeners();
    await _storage.saveHabits(_habits);
  }

  // ---- Tema ----
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }
}

/// Acceso al estado desde cualquier widget: `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppState> {
  AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No se encontró AppScope en el árbol de widgets');
    return scope!.notifier!;
  }
}
