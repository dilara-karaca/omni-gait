import 'package:flutter/material.dart';

/// OmniGait renk paleti.
/// Uygulamadaki tüm renkler buradan kullanılır; renk değişecekse sadece burası değişir.
abstract final class AppColors {
  // Ana renk
  static const primary = Color(0xFF1F8A9E); // turkuaz
  static const primaryLight = Color(0xFFE4F3F5);

  // Açık tema yüzeyleri ve yazılar
  static const background = Color(0xFFF5F7F9);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1D2733);
  static const textSecondary = Color(0xFF5F6B78);
  static const border = Color(0xFFE1E6EB);

  // Koyu tema yüzeyleri ve yazılar
  static const darkBackground = Color(0xFF12181F);
  static const darkSurface = Color(0xFF1C242D);
  static const darkTextPrimary = Color(0xFFE8EDF2);
  static const darkTextSecondary = Color(0xFF9AA6B2);
  static const darkBorder = Color(0xFF2C3640);

  // Durum renkleri
  static const success = Color(0xFF2E9E5B); // yeşil: hedefte
  static const warning = Color(0xFFE8962E); // turuncu: takipte, doktor bakacak
  static const danger = Color(0xFFD64545); // kırmızı: SADECE acil durumlar (ör. oksijen düşük)
  static const neutral = Color(0xFF98A2AD); // gri: cihaz veya bağlantı sorunu

  // Grafiklerde bacak renkleri
  static const leftLeg = Color(0xFF7B61C9); // mor: sol bacak
  static const rightLeg = Color(0xFF1F8A9E); // turkuaz: sağ bacak
}
