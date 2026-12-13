import '../models/exercise.dart';

/// Uygulamadaki egzersiz kütüphanesi (Parkinson yürüyüş bozukluğu).
/// Web panelindeki fizyoterapist ekranı da AYNI id listesini kullanmalı
/// (docs/mobil_veri_sozlesmesi.md).
/// Metinler çeviri tablosunda (`ex.<id>.*`). Yeni egzersiz eklerken üç dile de ekleyin.
abstract final class ExerciseLibrary {
  static const all = <Exercise>[
    Exercise(id: 'big_steps', category: ExerciseCategory.walking, stepCount: 4, hasNote: true),
    Exercise(id: 'arm_swing_walk', category: ExerciseCategory.walking, stepCount: 3),
    Exercise(id: 'rhythm_walk', category: ExerciseCategory.walking, stepCount: 4, defaultCueBpm: 100),
    Exercise(id: 'turn_practice', category: ExerciseCategory.walking, stepCount: 4, hasNote: true),
    Exercise(id: 'sit_to_stand', category: ExerciseCategory.strength, stepCount: 4, hasNote: true),
    Exercise(id: 'heel_raise', category: ExerciseCategory.strength, stepCount: 3, hasNote: true),
    Exercise(id: 'chest_stretch', category: ExerciseCategory.stretch, stepCount: 3),
    Exercise(id: 'calf_stretch', category: ExerciseCategory.stretch, stepCount: 3),
    Exercise(id: 'side_step', category: ExerciseCategory.balance, stepCount: 3, hasNote: true),
    Exercise(id: 'single_leg', category: ExerciseCategory.balance, stepCount: 3, hasNote: true),
  ];

  static Exercise byId(String id) => all.firstWhere(
        (e) => e.id == id,
        orElse: () => throw ArgumentError('Kütüphanede olmayan egzersiz: $id'),
      );
}
