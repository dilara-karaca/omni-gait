/// Doktorun ebeveyne bıraktığı not (web panelinden).
class DoctorNote {
  const DoctorNote({required this.author, required this.date, required this.text});
  final String author;
  final DateTime date;

  /// Doktorun yazdığı metin; doktorun dilinde gelir, çevrilmez.
  final String text;

  factory DoctorNote.fromJson(Map<String, dynamic> j) => DoctorNote(
        author: j['author'] as String,
        date: DateTime.parse(j['date'] as String),
        text: j['text'] as String,
      );
}
