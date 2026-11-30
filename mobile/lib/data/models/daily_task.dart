enum TaskType { exercise, orthosis, medication, appointment }

/// Ana sayfadaki "Bugünün görevleri" listesindeki bir madde.
/// Egzersiz görevleri [exerciseId] ile Egzersizler ekranına bağlıdır.
class DailyTask {
  const DailyTask({
    required this.id,
    required this.type,
    required this.title,
    required this.detail,
    this.exerciseId,
    this.done = false,
  });

  final String id;
  final TaskType type;
  final String title;
  final String detail;
  final String? exerciseId;
  final bool done;

  DailyTask copyWith({bool? done}) => DailyTask(
        id: id,
        type: type,
        title: title,
        detail: detail,
        exerciseId: exerciseId,
        done: done ?? this.done,
      );
}
