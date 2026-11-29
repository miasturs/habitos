/// Entidad de dominio: una tarea con prioridad y fecha límite opcional.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.dueDate,
    this.priority = 1,
    this.done = false,
  });

  final String id;
  final String title;
  final DateTime? dueDate;

  /// 0 = baja, 1 = media, 2 = alta.
  final int priority;
  final bool done;

  Task copyWith({bool? done}) => Task(
        id: id,
        title: title,
        dueDate: dueDate,
        priority: priority,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate?.toIso8601String(),
        'priority': priority,
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        priority: (json['priority'] as num?)?.toInt() ?? 1,
        done: json['done'] as bool? ?? false,
      );
}
