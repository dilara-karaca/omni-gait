/// Belirtilerin daha çok görüldüğü taraf.
enum AffectedSide { left, right, both }

/// Hastanın profil bilgileri. Evre ve etkilenen tarafı doktor web panelinden girer.
class PatientProfile {
  const PatientProfile({
    required this.name,
    required this.ageYears,
    required this.stage,
    required this.affectedSide,
    required this.diagnosisYear,
    this.caregiverName,
  });

  /// Hastanın adı soyadı.
  final String name;
  final int ageYears;

  /// Hastalık evresi (Hoehn ve Yahr ölçeği, 1–5). Doktor girer.
  final int stage;
  final AffectedSide affectedSide;

  /// Tanının konduğu yıl.
  final int diagnosisYear;

  /// Hastaya bakan yakını (varsa). Uygulamayı o da kullanabilir.
  final String? caregiverName;

  factory PatientProfile.fromJson(Map<String, dynamic> j) => PatientProfile(
        name: j['name'] as String,
        ageYears: j['ageYears'] as int,
        stage: j['stage'] as int,
        affectedSide: AffectedSide.values.byName(j['affectedSide'] as String),
        diagnosisYear: j['diagnosisYear'] as int,
        caregiverName: j['caregiverName'] as String?,
      );
}
