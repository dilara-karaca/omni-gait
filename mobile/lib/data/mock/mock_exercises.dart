import '../models/exercise.dart';

/// ÖRNEK program. Gerçek programı fizyoterapist atar; buradaki egzersizler
/// sadece ekranları denemek içindir.
abstract final class MockExercises {
  static const physioName = 'Fzt. Demir';

  static const all = <Exercise>[
    Exercise(
      id: 'calf_stretch',
      name: 'Baldır germe',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 30,
      assignedToday: true,
      steps: [
        'Çocuğunuz yüzü duvara dönük, elleri duvarda dursun.',
        'Germe yapılacak bacak arkada, dizi düz, topuğu yerde olsun.',
        'Öndeki dizini hafifçe büküp öne doğru eğilsin.',
        'Baldırda gerilme hissedince bu konumda bekleyin.',
      ],
      note: 'Topuk yerden kalkmamalı.',
    ),
    Exercise(
      id: 'hamstring_stretch',
      name: 'Arka uyluk germe',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 30,
      steps: [
        'Çocuğunuz sırt üstü yatsın.',
        'Bir bacağını dizi düz olacak şekilde yavaşça kaldırın.',
        'Uyluğun arkasında gerilme hissedince bekleyin.',
        'Yavaşça indirip diğer bacakla tekrarlayın.',
      ],
    ),
    Exercise(
      id: 'butterfly',
      name: 'Kelebek germe',
      category: ExerciseCategory.stretch,
      sets: 3,
      holdSeconds: 20,
      steps: [
        'Çocuğunuz yere otursun, ayak tabanlarını birleştirsin.',
        'Dizlerini yavaşça yere doğru indirsin.',
        'Gerilme hissedince bekleyin, zorlamayın.',
      ],
    ),
    Exercise(
      id: 'heel_toe_rock',
      name: 'Topuk-parmak sallanma',
      category: ExerciseCategory.balance,
      sets: 2,
      reps: 10,
      assignedToday: true,
      steps: [
        'Çocuğunuz bir sandalyeye ya da duvara tutunarak ayakta dursun.',
        'Ağırlığını yavaşça topuklarına verip parmak uçlarını kaldırsın.',
        'Sonra yavaşça ayak tabanına geri dönsün.',
      ],
    ),
    Exercise(
      id: 'single_leg',
      name: 'Tek ayak üstünde durma',
      category: ExerciseCategory.balance,
      sets: 3,
      holdSeconds: 10,
      steps: [
        'Çocuğunuz bir yere tutunarak dursun.',
        'Bir ayağını hafifçe kaldırıp diğerinin üstünde dengede dursun.',
        'Süre bitince ayak değiştirin.',
      ],
      note: 'Düşmemesi için yanında durun.',
    ),
    Exercise(
      id: 'sit_to_stand',
      name: 'Sandalyeden kalkma',
      category: ExerciseCategory.strength,
      sets: 2,
      reps: 8,
      assignedToday: true,
      steps: [
        'Çocuğunuz sandalyede, ayakları yere tam basacak şekilde otursun.',
        'Ellerini kullanmadan ayağa kalksın.',
        'Yavaşça geri otursun.',
      ],
      note: 'Kalkarken topukları yerde kalsın.',
    ),
    Exercise(
      id: 'bridge',
      name: 'Köprü',
      category: ExerciseCategory.strength,
      sets: 2,
      reps: 10,
      steps: [
        'Çocuğunuz sırt üstü yatsın, dizleri bükük, ayakları yerde olsun.',
        'Kalçasını yavaşça yukarı kaldırsın.',
        '2 saniye bekleyip indirsin.',
      ],
    ),
  ];

  static Exercise byId(String id) => all.firstWhere((e) => e.id == id);

  /// Bu hafta egzersiz yapılan günler (1 = Pazartesi … 7 = Pazar).
  static const doneWeekdays = {1, 2, 3};
}
