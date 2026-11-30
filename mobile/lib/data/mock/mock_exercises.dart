import '../models/exercise.dart';

/// ÖRNEK program. Gerçek programı fizyoterapist atar; buradaki egzersizler
/// sadece ekranları denemek içindir. Metinler çeviri tablosunda (`ex.<id>.*`).
abstract final class MockExercises {
  static const physioName = 'Fzt. Demir';

  static const all = <Exercise>[
    Exercise(
      id: 'calf_stretch',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 30,
      stepCount: 4,
      hasNote: true,
      assignedToday: true,
    ),
    Exercise(
      id: 'hamstring_stretch',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 30,
      stepCount: 4,
    ),
    Exercise(
      id: 'butterfly',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 20,
      stepCount: 3,
    ),
    Exercise(
      id: 'heel_toe_rock',
      category: ExerciseCategory.balance,
      sets: 2,
      reps: 10,
      stepCount: 3,
      assignedToday: true,
    ),
    Exercise(
      id: 'single_leg',
      category: ExerciseCategory.balance,
      sets: 3,
      holdSeconds: 10,
      stepCount: 3,
      hasNote: true,
    ),
    Exercise(
      id: 'sit_to_stand',
      category: ExerciseCategory.strength,
      sets: 2,
      reps: 8,
      stepCount: 3,
      hasNote: true,
      assignedToday: true,
    ),
    Exercise(
      id: 'bridge',
      category: ExerciseCategory.strength,
      sets: 2,
      reps: 10,
      stepCount: 3,
    ),
  ];

  static Exercise byId(String id) => all.firstWhere((e) => e.id == id);

  /// Bu hafta egzersiz yapılan günler (1 = Pazartesi … 7 = Pazar).
  static const doneWeekdays = {1, 2, 3};
}
