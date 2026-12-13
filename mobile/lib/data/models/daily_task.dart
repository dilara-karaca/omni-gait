import '../../l10n/s.dart';
import 'care_plan.dart';

enum TaskType { exercise, medication }

/// "Bugünün görevleri" listesindeki bir madde. Tedavi planından otomatik oluşur.
class DailyTask {
  const DailyTask._({
    required this.id,
    required this.type,
    this.exercise,
    this.medication,
    this.time,
  });

  final String id;
  final TaskType type;
  final AssignedExercise? exercise;
  final Medication? medication;

  /// İlaç saati, "08:00" biçiminde.
  final String? time;

  /// Egzersiz görevleri Egzersizler ekranıyla aynı işareti paylaşır.
  String? get exerciseId => exercise?.id;

  String title(S s) => switch (type) {
        TaskType.exercise => exercise!.name(s),
        TaskType.medication => medication!.name,
      };

  String detail(S s) => switch (type) {
        TaskType.exercise => exercise!.dose(s),
        TaskType.medication => '$time · ${medication!.dose}',
      };

  /// Planın verilen gündeki görevleri: ilaç saatleri (saat sırasıyla), sonra egzersizler.
  static List<DailyTask> forDay(CarePlan plan, int weekday) {
    final meds = [
      for (final m in plan.medications)
        for (final t in m.times)
          DailyTask._(id: 'med_${m.id}_$t', type: TaskType.medication, medication: m, time: t),
    ]..sort((a, b) => a.time!.compareTo(b.time!));
    return [
      ...meds,
      for (final e in plan.exercisesOn(weekday))
        DailyTask._(id: 'ex_${e.id}', type: TaskType.exercise, exercise: e),
    ];
  }
}
