# OmniGait – Mobil Veri Sözleşmesi (Parkinson)

Bu belge, **mobil uygulamanın** web paneli ve cihazla hangi verileri, hangi biçimde alıp verdiğini anlatır. Uygulamayı hasta ya da ona bakan yakını kullanır. Web (Rana, Zehra), cihaz/sunucu (Bedirhan) ve mobil (Deniz, Dilara) ekipleri bu biçimde anlaşır. Bir alanın adı değişecekse önce bu belge güncellenir.

Mobil uygulamada **doktorla ilgili hiçbir bilgi koda gömülü değildir.** Hepsi web panelinden gelen tek bir *Tedavi Planı* JSON'ından okunur. Şu an aynı biçimde örnek bir JSON kullanılıyor: `mobile/lib/data/mock/mock_care_plan.dart`.

---

## 1. Web → Mobil: Tedavi Planı

**Önerilen uç nokta:** `GET /api/mobile/care-plan` (giriş yapan hastanın planı)

```json
{
  "patient": {
    "name": "Ahmet Yılmaz",
    "ageYears": 64,
    "stage": 2,
    "affectedSide": "left",
    "diagnosisYear": 2022,
    "caregiverName": "Ayşe Yılmaz"
  },
  "team": { "doctor": "Dr. Kaya", "physiotherapist": "Fzt. Demir" },
  "targets": {
    "score": 75, "freezing": 1, "speed": 1.0, "stride_length": 1.05,
    "turn_time": 3.0, "variability": 3.5, "arm_left": 25, "arm_right": 25,
    "clearance": 8, "trunk_lean": 12, "double_support": 28, "symmetry": 90,
    "heel_contact": 78, "calf": 1, "spo2_after": 94
  },
  "exercises": [
    {
      "exerciseId": "rhythm_walk",
      "sets": 2,
      "holdSeconds": 120,
      "reps": null,
      "cueBpm": 96,
      "weekdays": [1, 2, 3, 4, 5, 6, 7],
      "reminderTime": "11:00",
      "note": "İlacınızı aldıktan yaklaşık 1 saat sonra yapın.",
      "assignedBy": "Fzt. Demir"
    }
  ],
  "medications": [
    {
      "id": "levodopa",
      "name": "Levodopa/Karbidopa",
      "dose": "100/25 mg · 1 tablet",
      "times": ["08:00", "12:00", "16:00", "20:00"],
      "note": "Yemekten 30 dk önce alın.",
      "assignedBy": "Dr. Kaya"
    }
  ],
  "appointments": [
    { "date": "2026-12-22T10:30:00+03:00", "doctor": "Dr. Kaya", "place": "Nöroloji Polikliniği" }
  ],
  "reports": [
    { "date": "2026-12-09", "title": "Aylık değerlendirme", "note": "Adım uzunluğu ve hız artıyor.", "author": "Dr. Kaya" }
  ],
  "notes": [
    { "date": "2026-12-09", "author": "Dr. Kaya", "text": "Ritimli yürüyüşe her gün devam edin." }
  ],
  "treatments": [
    { "date": "2026-11-11", "title": "İlaç saati değişti" }
  ]
}
```

### Alanlar

| Alan | Açıklama | Panelde kim girer |
|---|---|---|
| `patient.stage` | Hastalık evresi, Hoehn ve Yahr ölçeği 1–5 | Doktor |
| `patient.affectedSide` | Belirtilerin daha çok olduğu taraf: `left`, `right` ya da `both` | Doktor |
| `patient.diagnosisYear` | Tanı yılı | Doktor |
| `patient.caregiverName` | Bakım veren yakını, yoksa `null` | Klinik |
| `targets` | Her sonuç için hedef (aşağıdaki tablo). Girilmeyen sonuç "hedefte" sayılır | Doktor |
| `exercises[].exerciseId` | Egzersiz kütüphanesindeki id (bölüm 3) | Fizyoterapist |
| `exercises[].sets` | Set sayısı | Fizyoterapist |
| `exercises[].holdSeconds` / `reps` | Süreli egzersizde saniye, tekrarlıda tekrar sayısı (biri dolu, diğeri `null`) | Fizyoterapist |
| `exercises[].cueBpm` | Ritim yardımcısının temposu (dakikada vuruş). Sadece ritimli egzersizlerde; `null` ise varsayılan (100) | Fizyoterapist |
| `exercises[].weekdays` | Hangi günler: 1 = Pazartesi … 7 = Pazar | Fizyoterapist |
| `exercises[].reminderTime` | Hatırlatma saati `"HH:mm"`, yoksa `null` | Fizyoterapist |
| `exercises[].note` | Bu hastaya özel not, yoksa `null` | Fizyoterapist |
| `medications[].times` | Günlük alım saatleri `"HH:mm"`. Parkinson ilacında saatler önemlidir; mobil "Sıradaki ilaç" olarak gösterir | Doktor |
| `medications[].note` | Kullanım notu, yoksa `null` | Doktor |
| `appointments[].date` | ISO 8601, saat dilimiyle | Klinik |
| `reports`, `notes` | Doktorun kendi yazdığı metin (çevrilmez) | Doktor |
| `treatments` | Gelişim grafiğinde işaretlenir (ilaç değişikliği, fizyoterapi başlangıcı…) | Doktor |

### Hedef (`targets`) anahtarları

| Anahtar | Sonuç | Birim | İyi yön |
|---|---|---|---|
| `score` | Yürüyüş skoru | 0–100 | yüksek |
| `freezing` | Testteki donma sayısı | kez | düşük |
| `speed` | Yürüme hızı | m/sn | yüksek |
| `stride_length` | Adım uzunluğu (aynı ayağın iki basışı arası) | m | yüksek |
| `turn_time` | 180° dönüş süresi | sn | düşük |
| `variability` | Adım süresi değişkenliği | % | düşük |
| `arm_left`, `arm_right` | Kol sallama açısı | derece | yüksek |
| `clearance` | Ayağı yerden kaldırma (az kalkan ayak) | cm | yüksek |
| `trunk_lean` | Gövdenin öne eğilmesi | derece | düşük |
| `double_support` | İki ayağın birlikte yerde kaldığı süre | % | düşük |
| `symmetry` | Sağ–sol adım süresi dengesi | % | yüksek |
| `heel_contact` | Topukla basma oranı (iki ayak ortalaması) | % | yüksek |
| `calf` | Baldır kası sertliği | 0 = düşük, 1 = orta, 2 = yüksek | düşük |
| `spo2_after` | Yürüyüş sonrası oksijen | % | yüksek |

---

## 2. Mobil → Web: Kullanıcının işaretledikleri

Doktor panelinde ilaç ve egzersiz uyumunun görünmesi için mobil şunları gönderir.

**Önerilen uç nokta:** `POST /api/mobile/adherence`

```json
{
  "date": "2026-12-12",
  "exercisesDone": ["big_steps", "rhythm_walk"],
  "medicationsTaken": [{ "id": "levodopa", "time": "08:00" }, { "id": "levodopa", "time": "12:00" }]
}
```

Bildirim açık/kapalı ve yazı boyutu tercihleri sadece telefonda tutulur, sunucuya gitmez.

---

## 3. Egzersiz kütüphanesi

Fizyoterapist ekranındaki egzersiz listesi **aynı id'leri** kullanmalı. Adı, adımları ve uyarı metni mobilde üç dilde (TR/EN/AR) hazır. Yeni egzersiz eklenecekse id'si önce burada ve mobildeki kütüphanede (`mobile/lib/data/library/exercise_library.dart`) tanımlanır.

| id | Ad | Kategori | Ritim yardımcısı |
|---|---|---|---|
| `big_steps` | Büyük adımlarla yürüme | Yürüyüş | – |
| `arm_swing_walk` | Kol sallayarak yürüme | Yürüyüş | – |
| `rhythm_walk` | Ritimle yürüme | Yürüyüş | var (varsayılan 100) |
| `turn_practice` | Güvenli dönüş çalışması | Yürüyüş | – |
| `sit_to_stand` | Sandalyeden kalkma | Güçlendirme | – |
| `heel_raise` | Parmak ucunda yükselme | Güçlendirme | – |
| `chest_stretch` | Göğüs açma | Germe | – |
| `calf_stretch` | Baldır germe | Germe | – |
| `side_step` | Yana adım | Denge | – |
| `single_leg` | Tek ayak üstünde durma | Denge | – |

---

## 4. Cihaz/Sunucu → Mobil: Ölçüm seansı

Raspberry Pi'nin işleyip sunucuya gönderdiği her ölçüm. Mobil ham sensör verisi almaz, sadece bu özeti alır. Eğriler adım döngüsünün %0–100'ü için **101 nokta**dır ve tüm adımların ortalamasıdır.

Test protokolü: 10 m yürü, geri dön, 3 tur. Ölçümden önce kullanıcı ilacın etkisinde olup olmadığını ve son dozun saatini girer (ya da uygulama ilaç planından hesaplar).

**Önerilen uç nokta:** `GET /api/mobile/sessions` (eskiden yeniye liste)

```json
{
  "id": "s6",
  "date": "2026-12-09T10:25:00+03:00",
  "medState": "on",
  "hoursSinceDose": 1.5,
  "score": 72,
  "usedSteps": 52,
  "durationS": 37.4,
  "spatio": {
    "speedMps": 1.02, "cadenceSpm": 113, "strideLengthM": 1.08,
    "stepTimeLeftS": 0.55, "stepTimeRightS": 0.51,
    "strideTimeCvPct": 3.4, "doubleSupportPct": 27
  },
  "strideTimesS": [30 sayı],
  "foot": {
    "left":  { "heelContactPct": 68, "initialContactShare": { "heel": 0.68, "flat": 0.27, "toe": 0.05 }, "loadSharePct": 47, "sensorPressure": [0.68, 0.45, 0.8, 0.4, 0.65] },
    "right": { "heelContactPct": 82, "initialContactShare": { "heel": 0.82, "flat": 0.13, "toe": 0.05 }, "loadSharePct": 53, "sensorPressure": [0.82, 0.4, 0.7, 0.45, 0.55] }
  },
  "clearance": { "left": 8.8, "right": 11.0 },
  "arms": {
    "left":  { "amplitudeDeg": 22, "curveDeg": [101 sayı] },
    "right": { "amplitudeDeg": 34, "curveDeg": [101 sayı] }
  },
  "trunk": { "forwardLeanDeg": 10, "sideLeanDeg": 3 },
  "freezing": {
    "timeline": [
      { "kind": "walk",   "fromS": 0,    "toS": 9.8 },
      { "kind": "turn",   "fromS": 9.8,  "toS": 12.5 },
      { "kind": "freeze", "fromS": 12.5, "toS": 13.7 },
      { "kind": "walk",   "fromS": 13.7, "toS": 23.5 }
    ]
  },
  "turning": { "durationS": 2.7, "steps": 5 },
  "calfMuscle": {
    "left":  { "level": "medium", "envelopePct": [101 sayı] },
    "right": { "level": "medium", "envelopePct": [101 sayı] }
  },
  "vitals": { "hrRestBpm": 74, "hrWalkBpm": 96, "spo2RestPct": 97, "spo2AfterPct": 96 }
}
```

| Alan | Sensör | Not |
|---|---|---|
| `medState` | – | `on` (ilaç etkisinde) ya da `off` (etkisi geçmiş). Farklı durumdaki ölçümler mobilde karşılaştırılmaz |
| `hoursSinceDose` | – | Son dozdan geçen saat, bilinmiyorsa `null` |
| `spatio`, `strideTimesS` | ayak IMU + FSR | `strideTimeCvPct` = adım sürelerinin değişkenlik katsayısı |
| `foot.*.sensorPressure` | FSR | 0–1 arası, sırası: topuk, dış kenar, başparmak kökü, serçe parmak kökü, başparmak |
| `clearance` | ToF | Ayağın yerden en çok kalktığı yükseklik, cm |
| `arms` | iki bileklik (IMU) | `curveDeg`: + öne, − arkaya |
| `trunk`, `turning` | bel IMU | derece / sn |
| `freezing.timeline` | IMU + FSR | `kind`: `walk`, `turn`, `freeze`; testin baştan sona akışı, sn |
| `calfMuscle.level` | EMG | `low`, `medium`, `high` (gevşemesi gereken anda kasılı kalma) |
| `calfMuscle.envelopePct` | EMG | seans içinde normalize, % |
| `vitals` | MAX30101/MAX32664 | yürüyüşten önce ve hemen sonra 1'er dakika |

Mobildeki karşılığı: `mobile/lib/data/models/gait_session.dart`.
