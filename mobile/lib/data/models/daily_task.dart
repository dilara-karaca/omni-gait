enum TaskType { exercise, orthosis, medication, appointment }

/// Ana sayfadaki "Bugünün görevleri" listesindeki bir madde.
class DailyTask {
  const DailyTask({
    required this.id,
    required this.type,
    required this.title,
    required this.detail,
    this.done = false,
  });

  final String id;
  final TaskType type;
  final String title;
  final String detail;
  final bool done;

  DailyTask copyWith({bool? done}) => DailyTask(
        id: id,
        type: type,
        title: title,
        detail: detail,
        done: done ?? this.done,
      );
}
