import 'package:flutter/foundation.dart';

/// Bugün tamamlanan egzersizler. Ana Sayfa ve Egzersizler aynı yerden okur,
/// böylece bir yerde işaretlenen diğerinde de işaretli görünür.
/// Şimdilik sadece uygulama açıkken tutulur; sunucu gelince kalıcı olacak.
class ExerciseStore {
  ExerciseStore._();
  static final instance = ExerciseStore._();

  final ValueNotifier<Set<String>> doneToday = ValueNotifier({'calf_stretch'});

  bool isDone(String id) => doneToday.value.contains(id);

  void setDone(String id, bool done) {
    final next = {...doneToday.value};
    done ? next.add(id) : next.remove(id);
    doneToday.value = next;
  }

  void toggle(String id) => setDone(id, !isDone(id));
}
