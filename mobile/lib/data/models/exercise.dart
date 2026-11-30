/// Egzersiz kategorisi.
enum ExerciseCategory { stretch, strength, balance }

extension ExerciseCategoryText on ExerciseCategory {
  String get label => switch (this) {
        ExerciseCategory.stretch => 'Germe',
        ExerciseCategory.strength => 'Güçlendirme',
        ExerciseCategory.balance => 'Denge',
      };
}

/// Fizyoterapistin atadığı tek bir egzersiz.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.sets,
    required this.steps,
    this.reps,
    this.holdSeconds,
    this.note,
    this.assignedToday = false,
  });

  final String id;
  final String name;
  final ExerciseCategory category;
  final int sets;

  /// Tekrar sayısı (tekrarlı egzersizlerde).
  final int? reps;

  /// Bekleme süresi, saniye (germe gibi süreli egzersizlerde).
  final int? holdSeconds;

  /// Ebeveyn için adım adım anlatım.
  final List<String> steps;

  /// Fizyoterapistin notu (ör. "Ortezsiz yapın").
  final String? note;
  final bool assignedToday;

  bool get isTimed => holdSeconds != null;

  /// "3 × 30 sn" ya da "2 × 10 tekrar".
  String get dose =>
      isTimed ? '$sets × $holdSeconds sn' : '$sets × ${reps ?? 0} tekrar';
}
