class DoctorNote {
  const DoctorNote({required this.author, required this.date, required this.textKey});
  final String author;
  final DateTime date;

  /// Notun metni. Gerçek uygulamada sunucudan gelecek; örnek veride çeviri anahtarı.
  final String textKey;
}
