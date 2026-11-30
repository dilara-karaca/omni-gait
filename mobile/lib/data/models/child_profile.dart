/// Serebral palside etkilenen taraf.
enum AffectedSide { left, right, both }

/// Çocuğun profil bilgileri. GMFCS seviyesi ve tedavi hedeflerini doktor girer.
class ChildProfile {
  const ChildProfile({
    required this.name,
    required this.ageYears,
    required this.gmfcsLevel,
    required this.affectedSide,
    required this.parentName,
    required this.doctorName,
  });

  final String name;
  final int ageYears;

  /// GMFCS kaba motor fonksiyon seviyesi (I–V). Yürüyebilen çocuklar I–III.
  final int gmfcsLevel;
  final AffectedSide affectedSide;
  final String parentName;
  final String doctorName;
}
