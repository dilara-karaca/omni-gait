/// WEB PANELİNDEN GELECEK tedavi planının ÖRNEK hali.
/// Sunucu hazır olunca bu dosya kullanılmayacak; aynı biçimde JSON sunucudan gelecek.
/// Biçimin açıklaması: docs/mobil_veri_sozlesmesi.md
const Map<String, dynamic> mockCarePlanJson = {
  'child': {
    'name': 'Elif',
    'ageYears': 8,
    'gmfcsLevel': 2,
    'affectedSide': 'both',
    'parentName': 'Ayşe',
  },
  'team': {
    'doctor': 'Dr. Kaya',
    'physiotherapist': 'Fzt. Demir',
  },
  'targets': {
    'score': 80,
    'heel_left': 80,
    'heel_right': 80,
    'knee_stance': 15,
    'pelvis_tilt': 15,
    'symmetry': 90,
    'speed': 0.90,
    'scissor': 3,
    'calf': 1,
    'pci': 0.60,
    'spo2_after': 95,
  },
  'exercises': [
    {
      'exerciseId': 'calf_stretch',
      'sets': 3,
      'holdSeconds': 30,
      'weekdays': [1, 2, 3, 4, 5, 6, 7],
      'reminderTime': '17:00',
      'note': null,
      'assignedBy': 'Fzt. Demir',
    },
    {
      'exerciseId': 'heel_toe_rock',
      'sets': 2,
      'reps': 10,
      'weekdays': [1, 2, 3, 4, 5, 6, 7],
      'reminderTime': '17:00',
      'note': null,
      'assignedBy': 'Fzt. Demir',
    },
    {
      'exerciseId': 'sit_to_stand',
      'sets': 2,
      'reps': 8,
      'weekdays': [1, 3, 5],
      'reminderTime': '17:00',
      'note': 'Yorulursa ikinci seti yapmayın.',
      'assignedBy': 'Fzt. Demir',
    },
    {
      'exerciseId': 'hamstring_stretch',
      'sets': 3,
      'holdSeconds': 30,
      'weekdays': [2, 4, 6],
      'reminderTime': null,
      'note': null,
      'assignedBy': 'Fzt. Demir',
    },
    {
      'exerciseId': 'single_leg',
      'sets': 3,
      'holdSeconds': 10,
      'weekdays': [2, 4, 6],
      'reminderTime': null,
      'note': null,
      'assignedBy': 'Fzt. Demir',
    },
  ],
  'medications': [
    {
      'id': 'med_vitd',
      'name': 'D vitamini',
      'dose': '1 doz',
      'times': ['09:00'],
      'assignedBy': 'Dr. Kaya',
    },
  ],
  'orthosis': {
    'hoursPerDay': 6,
    'assignedBy': 'Dr. Kaya',
  },
  'appointments': [
    {
      'date': '2026-12-10T10:30:00',
      'doctor': 'Dr. Kaya',
      'place': 'Çocuk Ortopedi Polikliniği',
    },
  ],
  'reports': [
    {'date': '2026-11-26', 'title': 'Aylık değerlendirme', 'note': 'İyileşme görülüyor.', 'author': 'Dr. Kaya'},
    {'date': '2026-10-29', 'title': 'Aylık değerlendirme', 'note': 'Tedaviye devam.', 'author': 'Dr. Kaya'},
    {'date': '2026-10-01', 'title': 'İlk değerlendirme', 'note': 'Ortez ve fizyoterapi başlandı.', 'author': 'Dr. Kaya'},
  ],
  'notes': [
    {
      'date': '2026-11-26',
      'author': 'Dr. Kaya',
      'text': 'Topuk basma güzel gidiyor. Germe egzersizine her gün devam edelim.',
    },
  ],
  'treatments': [
    {'date': '2026-11-02', 'title': 'Botoks'},
    {'date': '2026-11-16', 'title': 'Yeni ortez'},
  ],
};
