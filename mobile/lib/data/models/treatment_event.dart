/// Gelişim grafiğinde işaretlenen tedavi olayı (botoks, ortez değişimi, seri alçı vb.).
class TreatmentEvent {
  const TreatmentEvent({required this.date, required this.titleKey});
  final DateTime date;

  /// Başlığın çeviri anahtarı (ör. 'mock.botox').
  final String titleKey;
}
