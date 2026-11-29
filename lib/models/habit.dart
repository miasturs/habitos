/// Convierte una fecha a la clave `yyyy-MM-dd` usada para registrar cumplimientos.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Entidad de dominio: un hábito con el historial de días cumplidos.
class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.completedDates = const [],
  });

  final String id;
  final String name;
  final List<String> completedDates;

  bool isDoneOn(DateTime day) => completedDates.contains(dateKey(day));

  Habit toggleOn(DateTime day) {
    final key = dateKey(day);
    final updated = List<String>.from(completedDates);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }
    return Habit(id: id, name: name, completedDates: updated);
  }

  /// Racha actual: días consecutivos cumplidos hasta hoy (o hasta ayer si hoy
  /// todavía no se marca).
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isDoneOn(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'completedDates': completedDates,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        completedDates: (json['completedDates'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
      );
}
