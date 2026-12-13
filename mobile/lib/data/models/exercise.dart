import '../../l10n/s.dart';

/// Egzersiz kategorisi.
enum ExerciseCategory { walking, stretch, strength, balance }

extension ExerciseCategoryText on ExerciseCategory {
  String label(S s) => s.t('ex.cat.$name');
}

/// Egzersiz kütüphanesindeki bir egzersizin tanımı (uygulamada sabit, üç dilde).
/// Fizyoterapist web panelinden bu kütüphaneden [id] ile egzersiz atar.
/// Ad, adımlar ve not metinleri çeviri tablosundaki `ex.<id>.*` anahtarlarından gelir.
class Exercise {
  const Exercise({
    required this.id,
    required this.category,
    required this.stepCount,
    this.hasNote = false,
    this.defaultCueBpm,
  });

  final String id;
  final ExerciseCategory category;

  /// Adım adım anlatımın kaç adım olduğu.
  final int stepCount;
  final bool hasNote;

  /// Ritim yardımcısı kullanılan egzersizlerde varsayılan tempo (dakikada vuruş).
  /// null ise bu egzersizde ritim yardımcısı yoktur.
  final int? defaultCueBpm;

  bool get usesRhythm => defaultCueBpm != null;

  String name(S s) => s.t('ex.$id.name');

  List<String> steps(S s) => [for (var i = 1; i <= stepCount; i++) s.t('ex.$id.s$i')];

  /// Kütüphanedeki genel uyarı (ör. "Bir sandalye yakınınızda olsun").
  String? libraryNote(S s) => hasNote ? s.t('ex.$id.note') : null;
}
