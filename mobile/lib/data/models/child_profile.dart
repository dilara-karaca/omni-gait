/// Serebral palside etkilenen taraf.
enum AffectedSide { left, right, both }

/// Çocuğun profil bilgileri. GMFCS seviyesi ve etkilenen tarafı doktor web panelinden girer.
class ChildProfile {
  const ChildProfile({
    required this.name,
    required this.ageYears,
    required this.gmfcsLevel,
    required this.affectedSide,
    required this.parentName,
  });

  final String name;
  final int ageYears;

  /// GMFCS kaba motor fonksiyon seviyesi (I–V). Yürüyebilen çocuklar I–III.
  final int gmfcsLevel;
  final AffectedSide affectedSide;

  /// Uygulamayı kullanan ebeveynin adı (hesap bilgisinden).
  final String parentName;

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        name: j['name'] as String,
        ageYears: j['ageYears'] as int,
        gmfcsLevel: j['gmfcsLevel'] as int,
        affectedSide: AffectedSide.values.byName(j['affectedSide'] as String),
        parentName: j['parentName'] as String,
      );
}
