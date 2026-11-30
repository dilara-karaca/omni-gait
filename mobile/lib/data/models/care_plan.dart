import '../../l10n/s.dart';
import '../library/exercise_library.dart';
import 'child_profile.dart';
import 'doctor_note.dart';
import 'exercise.dart';
import 'report.dart';
import 'treatment_event.dart';

/// Web panelinden (doktor / fizyoterapist) mobile gelen TEDAVİ PLANI.
/// Mobil uygulamada doktorla ilgili her şey bu veriden okunur; hiçbiri koda gömülü değildir.
/// JSON biçimi: docs/mobil_veri_sozlesmesi.md
class CarePlan {
  const CarePlan({
    required this.child,
    required this.team,
    required this.targets,
    required this.exercises,
    required this.medications,
    required this.orthosis,
    required this.appointments,
    required this.reports,
    required this.notes,
    required this.treatments,
  });

  final ChildProfile child;
  final CareTeam team;

  /// Doktorun bu çocuk için girdiği hedefler (sonuç id'si → değer).
  final Map<String, double> targets;
  final List<AssignedExercise> exercises;
  final List<Medication> medications;
  final OrthosisPlan? orthosis;
  final List<Appointment> appointments; // yakından uzağa
  final List<DoctorReport> reports; // yeniden eskiye
  final List<DoctorNote> notes; // yeniden eskiye
  final List<TreatmentEvent> treatments;

  DoctorNote? get latestNote => notes.isEmpty ? null : notes.first;
  Appointment? get nextAppointment => appointments.isEmpty ? null : appointments.first;

  /// Verilen gün (1 = Pazartesi … 7 = Pazar) için atanmış egzersizler.
  List<AssignedExercise> exercisesOn(int weekday) =>
      exercises.where((e) => e.weekdays.contains(weekday)).toList();

  factory CarePlan.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        [for (final e in (j[key] as List? ?? const [])) f(e as Map<String, dynamic>)];
    return CarePlan(
      child: ChildProfile.fromJson(j['child'] as Map<String, dynamic>),
      team: CareTeam.fromJson(j['team'] as Map<String, dynamic>),
      targets: {
        for (final e in (j['targets'] as Map<String, dynamic>).entries)
          e.key: (e.value as num).toDouble(),
      },
      exercises: list('exercises', AssignedExercise.fromJson),
      medications: list('medications', Medication.fromJson),
      orthosis: j['orthosis'] == null
          ? null
          : OrthosisPlan.fromJson(j['orthosis'] as Map<String, dynamic>),
      appointments: list('appointments', Appointment.fromJson)
        ..sort((a, b) => a.date.compareTo(b.date)),
      reports: list('reports', DoctorReport.fromJson)
        ..sort((a, b) => b.date.compareTo(a.date)),
      notes: list('notes', DoctorNote.fromJson)..sort((a, b) => b.date.compareTo(a.date)),
      treatments: list('treatments', TreatmentEvent.fromJson),
    );
  }
}

class CareTeam {
  const CareTeam({required this.doctor, required this.physiotherapist});
  final String doctor;
  final String physiotherapist;

  factory CareTeam.fromJson(Map<String, dynamic> j) => CareTeam(
        doctor: j['doctor'] as String,
        physiotherapist: j['physiotherapist'] as String,
      );
}

/// Fizyoterapistin atadığı egzersiz: kütüphanedeki egzersiz + doz + günler.
class AssignedExercise {
  const AssignedExercise({
    required this.exercise,
    required this.sets,
    required this.weekdays,
    required this.assignedBy,
    this.reps,
    this.holdSeconds,
    this.reminderTime,
    this.note,
  });

  final Exercise exercise;
  final int sets;
  final int? reps;
  final int? holdSeconds;

  /// Hangi günler yapılacak (1 = Pazartesi … 7 = Pazar).
  final Set<int> weekdays;

  /// Hatırlatma saati, "17:00" biçiminde (yoksa hatırlatma yok).
  final String? reminderTime;

  /// Fizyoterapistin bu çocuğa özel notu (kendi dilinde).
  final String? note;
  final String assignedBy;

  String get id => exercise.id;
  bool get isTimed => holdSeconds != null;
  ExerciseCategory get category => exercise.category;
  String name(S s) => exercise.name(s);

  /// "3 × 30 sn" ya da "2 × 10 tekrar".
  String dose(S s) => isTimed
      ? s.t('ex.doseTimed', {'sets': sets, 'sec': holdSeconds})
      : s.t('ex.doseReps', {'sets': sets, 'reps': reps ?? 0});

  /// "Her gün" ya da "Pzt, Çar, Cum".
  String daysText(S s) => weekdays.length == 7
      ? s.t('ex.everyDay')
      : ([...weekdays]..sort()).map(s.weekday).join(', ');

  factory AssignedExercise.fromJson(Map<String, dynamic> j) => AssignedExercise(
        exercise: ExerciseLibrary.byId(j['exerciseId'] as String),
        sets: j['sets'] as int,
        reps: j['reps'] as int?,
        holdSeconds: j['holdSeconds'] as int?,
        weekdays: {for (final d in j['weekdays'] as List) d as int},
        reminderTime: j['reminderTime'] as String?,
        note: j['note'] as String?,
        assignedBy: j['assignedBy'] as String,
      );
}

/// Doktorun atadığı ilaç.
class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.times,
    required this.assignedBy,
  });

  final String id;
  final String name;
  final String dose;

  /// Günlük alım saatleri, "09:00" biçiminde.
  final List<String> times;
  final String assignedBy;

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
        id: j['id'] as String,
        name: j['name'] as String,
        dose: j['dose'] as String,
        times: [for (final t in j['times'] as List) t as String],
        assignedBy: j['assignedBy'] as String,
      );
}

/// Ortez (AFO) kullanım planı.
class OrthosisPlan {
  const OrthosisPlan({required this.hoursPerDay, required this.assignedBy});
  final int hoursPerDay;
  final String assignedBy;

  factory OrthosisPlan.fromJson(Map<String, dynamic> j) => OrthosisPlan(
        hoursPerDay: j['hoursPerDay'] as int,
        assignedBy: j['assignedBy'] as String,
      );
}

class Appointment {
  const Appointment({required this.date, required this.doctor, this.place});
  final DateTime date;
  final String doctor;
  final String? place;

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        // Saat dilimi bilgisiyle gelir; telefonun yerel saatine çevrilir.
        date: DateTime.parse(j['date'] as String).toLocal(),
        doctor: j['doctor'] as String,
        place: j['place'] as String?,
      );
}
