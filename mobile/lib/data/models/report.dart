/// Doktor raporu (Raporlarım listesi, web panelinden).
class DoctorReport {
  const DoctorReport({
    required this.date,
    required this.title,
    required this.note,
    required this.author,
  });

  final DateTime date;
  final String title;
  final String note;
  final String author;

  factory DoctorReport.fromJson(Map<String, dynamic> j) => DoctorReport(
        date: DateTime.parse(j['date'] as String),
        title: j['title'] as String,
        note: j['note'] as String? ?? '',
        author: j['author'] as String,
      );
}
