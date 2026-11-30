/// Gelişim grafiğinde işaretlenen tedavi olayı (botoks, ortez değişimi, seri alçı vb.).
class TreatmentEvent {
  const TreatmentEvent({required this.date, required this.title});
  final DateTime date;
  final String title;
}
