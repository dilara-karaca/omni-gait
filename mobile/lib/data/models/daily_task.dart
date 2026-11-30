enum TaskType { exercise, orthosis, medication, appointment }

/// Ana sayfadaki "Bugünün görevleri" listesindeki bir madde.
/// Egzersiz görevleri [exerciseId] ile Egzersizler ekranına bağlıdır;
/// diğerlerinin metinleri çeviri anahtarlarıyla ([titleKey], [detailKey]) gelir.
class DailyTask {
  const DailyTask({
    required this.id,
    required this.type,
    this.titleKey,
    this.detailKey,
    this.exerciseId,
    this.done = false,
  });

  final String id;
  final TaskType type;
  final String? titleKey;
  final String? detailKey;
  final String? exerciseId;
  final bool done;
}
