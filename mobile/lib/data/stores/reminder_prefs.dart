import 'package:flutter/foundation.dart';

/// Bildirim tercihleri. Hatırlatıcıların KENDİSİ doktorun planından gelir;
/// kullanıcı sadece bildirimin gelip gelmeyeceğini seçer.
/// Anahtar örnekleri: 'med_levodopa', 'exercises'.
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
