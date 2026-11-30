/// Gelişim grafiğinde işaretlenen tedavi olayı (botoks, ortez değişimi, seri alçı vb.).
class TreatmentEvent {
  const TreatmentEvent({required this.date, required this.title});
  final DateTime date;
  final String title;

  factory TreatmentEvent.fromJson(Map<String, dynamic> j) => TreatmentEvent(
        date: DateTime.parse(j['date'] as String),
        title: j['title'] as String,
      );
}
