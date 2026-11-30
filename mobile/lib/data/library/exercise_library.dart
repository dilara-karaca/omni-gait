import '../models/exercise.dart';

/// Uygulamadaki egzersiz kütüphanesi. Web panelindeki fizyoterapist ekranı da
/// AYNI id listesini kullanmalı (docs/mobil_veri_sozlesmesi.md).
/// Metinler çeviri tablosunda (`ex.<id>.*`). Yeni egzersiz eklerken üç dile de ekleyin.
abstract final class ExerciseLibrary {
  static const all = <Exercise>[
    Exercise(id: 'calf_stretch', category: ExerciseCategory.stretch, stepCount: 4, hasNote: true),
    Exercise(id: 'hamstring_stretch', category: ExerciseCategory.stretch, stepCount: 4),
    Exercise(id: 'butterfly', category: ExerciseCategory.stretch, stepCount: 3),
    Exercise(id: 'heel_toe_rock', category: ExerciseCategory.balance, stepCount: 3),
    Exercise(id: 'single_leg', category: ExerciseCategory.balance, stepCount: 3, hasNote: true),
    Exercise(id: 'sit_to_stand', category: ExerciseCategory.strength, stepCount: 3, hasNote: true),
    Exercise(id: 'bridge', category: ExerciseCategory.strength, stepCount: 3),
  ];

  static Exercise byId(String id) => all.firstWhere(
        (e) => e.id == id,
        orElse: () => throw ArgumentError('Kütüphanede olmayan egzersiz: $id'),
      );
}
