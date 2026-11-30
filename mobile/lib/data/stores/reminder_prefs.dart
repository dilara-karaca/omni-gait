import 'package:flutter/foundation.dart';

/// Ebeveynin bildirim tercihleri. Hatırlatıcıların KENDİSİ doktorun planından gelir;
/// ebeveyn sadece bildirimin gelip gelmeyeceğini seçer.
/// Anahtar örnekleri: 'med_med_vitd', 'exercises', 'orthosis'.
class ReminderPrefs {
  ReminderPrefs._();
  static final instance = ReminderPrefs._();

  /// Bildirimi KAPATILAN hatırlatıcılar (varsayılan: hepsi açık).
  final ValueNotifier<Set<String>> muted = ValueNotifier(<String>{});

  bool isOn(String key) => !muted.value.contains(key);

  void set(String key, bool on) {
    final next = {...muted.value};
    on ? next.remove(key) : next.add(key);
    muted.value = next;
  }
}
