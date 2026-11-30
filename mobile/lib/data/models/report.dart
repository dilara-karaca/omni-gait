/// Doktor raporu (Raporlarım listesi).
class DoctorReport {
  const DoctorReport({
    required this.date,
    required this.titleKey,
    required this.noteKey,
    required this.author,
  });

  final DateTime date;

  /// Başlık ve notun çeviri anahtarları. Gerçek uygulamada sunucudan gelecek.
  final String titleKey;
  final String noteKey;
  final String author;
}
