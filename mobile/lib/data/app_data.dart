import 'mock/mock_care_plan.dart';
import 'models/care_plan.dart';
import 'repository/care_repository.dart';

/// Uygulamanın kullandığı güncel veriler.
/// Tedavi planı (doktor/fizyoterapistin girdikleri) web panelinden gelir.
abstract final class AppData {
  /// Açılışta örnek planla başlar; [load] ile kaynaktan yenilenir.
  static CarePlan plan = CarePlan.fromJson(mockCarePlanJson);

  static Future<void> load(CareRepository repo) async {
    plan = await repo.loadCarePlan();
  }
}
