import '../../l10n/s.dart';
import 'care_plan.dart';

enum TaskType { exercise, medication, orthosis }

/// "Bugünün görevleri" listesindeki bir madde. Tedavi planından otomatik oluşur.
class DailyTask {
  const DailyTask._({
    required this.id,
    required this.type,
    this.exercise,
    this.medication,
    this.time,
    this.orthosis,
  });

  final String id;
  final TaskType type;
  final AssignedExercise? exercise;
  final Medication? medication;
  final String? time;
  final OrthosisPlan? orthosis;

  /// Egzersiz görevleri Egzersizler ekranıyla aynı işareti paylaşır.
  String? get exerciseId => exercise?.id;

  String title(S s) => switch (type) {
        TaskType.exercise => exercise!.name(s),
        TaskType.medication => medication!.name,
        TaskType.orthosis => s.t('profile.remOrthosis'),
      };

  String detail(S s) => switch (type) {
        TaskType.exercise => exercise!.dose(s),
        TaskType.medication => '${medication!.dose} · $time',
        TaskType.orthosis => s.t('task.orthosisHours', {'h': orthosis!.hoursPerDay}),
      };

  /// Planın verilen gündeki görevleri: egzersizler, ilaç saatleri, ortez.
  static List<DailyTask> forDay(CarePlan plan, int weekday) => [
        for (final e in plan.exercisesOn(weekday))
          DailyTask._(id: 'ex_${e.id}', type: TaskType.exercise, exercise: e),
        for (final m in plan.medications)
          for (final t in m.times)
            DailyTask._(
                id: 'med_${m.id}_$t', type: TaskType.medication, medication: m, time: t),
        if (plan.orthosis != null)
          DailyTask._(id: 'orthosis', type: TaskType.orthosis, orthosis: plan.orthosis),
      ];
}
