import '../mock/mock_care_plan.dart';
import '../models/care_plan.dart';

/// Tedavi planının nereden geleceği. Ekranlar bu arayüzü bilmez, AppData'dan okur.
abstract interface class CareRepository {
  Future<CarePlan> loadCarePlan();
}

/// Şimdilik: örnek JSON. Web hazır olunca yerine ApiCareRepository yazılacak
/// (GET /api/mobile/care-plan → aynı JSON).
class MockCareRepository implements CareRepository {
  const MockCareRepository();

  @override
  Future<CarePlan> loadCarePlan() async => CarePlan.fromJson(mockCarePlanJson);
}
