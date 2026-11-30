import '../../l10n/s.dart';

/// Egzersiz kategorisi.
enum ExerciseCategory { stretch, strength, balance }

extension ExerciseCategoryText on ExerciseCategory {
  String label(S s) => s.t('ex.cat.$name');
}

/// Fizyoterapistin atadığı tek bir egzersiz.
/// Ad, adımlar ve not metinleri çeviri tablosundaki `ex.<id>.*` anahtarlarından gelir.
class Exercise {
  const Exercise({
    required this.id,
    required this.category,
    required this.sets,
    required this.stepCount,
    this.reps,
    this.holdSeconds,
    this.hasNote = false,
    this.assignedToday = false,
  });

  final String id;
  final ExerciseCategory category;
  final int sets;

  /// Tekrar sayısı (tekrarlı egzersizlerde).
  final int? reps;

  /// Bekleme süresi, saniye (germe gibi süreli egzersizlerde).
  final int? holdSeconds;

  /// Adım adım anlatımın kaç adım olduğu.
  final int stepCount;
  final bool hasNote;
  final bool assignedToday;

  bool get isTimed => holdSeconds != null;

  String name(S s) => s.t('ex.$id.name');

  List<String> steps(S s) => [for (var i = 1; i <= stepCount; i++) s.t('ex.$id.s$i')];

  /// Fizyoterapistin notu (ör. "Topuk yerden kalkmamalı").
  String? note(S s) => hasNote ? s.t('ex.$id.note') : null;

  /// "3 × 30 sn" ya da "2 × 10 tekrar".
  String dose(S s) => isTimed
      ? s.t('ex.doseTimed', {'sets': sets, 'sec': holdSeconds})
      : s.t('ex.doseReps', {'sets': sets, 'reps': reps ?? 0});
}
