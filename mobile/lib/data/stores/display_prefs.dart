import 'package:flutter/foundation.dart';

/// Yazı boyutu seçenekleri. Uygulama geniş bir yaş aralığı için olduğundan
/// Profil > Ayarlar'dan büyütülebilir.
enum TextSize { normal, large, xlarge }

extension TextSizeScale on TextSize {
  double get scale => switch (this) {
        TextSize.normal => 1.0,
        TextSize.large => 1.15,
        TextSize.xlarge => 1.3,
      };
}

/// Görünüm tercihleri. Şimdilik uygulama açıkken tutulur.
class DisplayPrefs {
  DisplayPrefs._();
  static final instance = DisplayPrefs._();

  final ValueNotifier<TextSize> textSize = ValueNotifier(TextSize.normal);
}
