# OmniGait – Mobil Veri Sözleşmesi

Bu belge, **ebeveyn mobil uygulamasının** web paneli ve cihazla hangi verileri, hangi biçimde alıp verdiğini anlatır. Web (Rana, Zehra), cihaz/sunucu (Bedirhan) ve mobil (Deniz, Dilara) ekipleri bu biçimde anlaşır. Alan adı değişecekse önce bu belge güncellenir.

Mobil uygulamada **doktorla ilgili hiçbir bilgi koda gömülü değildir.** Hepsi web panelinden gelen tek bir *Tedavi Planı* JSON'ından okunur. Şu an aynı biçimde örnek bir JSON kullanılıyor: `mobile/lib/data/mock/mock_care_plan.dart`.

---

## 1. Web → Mobil: Tedavi Planı

**Önerilen uç nokta:** `GET /api/mobile/care-plan` (giriş yapan ebeveynin çocuğunun planı)

```json
{
  "child": {
    "name": "Elif",
    "ageYears": 8,
    "gmfcsLevel": 2,
    "affectedSide": "both",
    "parentName": "Ayşe"
  },
  "team": { "doctor": "Dr. Kaya", "physiotherapist": "Fzt. Demir" },
  "targets": {
    "score": 80, "heel_left": 80, "heel_right": 80, "knee_stance": 15,
    "pelvis_tilt": 15, "symmetry": 90, "speed": 0.9, "scissor": 3,
    "calf": 1, "pci": 0.6, "spo2_after": 95
  },
  "exercises": [
    {
      "exerciseId": "calf_stretch",
      "sets": 3,
      "holdSeconds": 30,
      "reps": null,
      "weekdays": [1, 2, 3, 4, 5, 6, 7],
      "reminderTime": "17:00",
      "note": "Yorulursa ikinci seti yapmayın.",
      "assignedBy": "Fzt. Demir"
    }
  ],
  "medications": [
    { "id": "med_vitd", "name": "D vitamini", "dose": "1 doz", "times": ["09:00"], "assignedBy": "Dr. Kaya" }
  ],
  "orthosis": { "hoursPerDay": 6, "assignedBy": "Dr. Kaya" },
  "appointments": [
    { "date": "2026-12-10T10:30:00+03:00", "doctor": "Dr. Kaya", "place": "Çocuk Ortopedi Polikliniği" }
  ],
  "reports": [
    { "date": "2026-11-26", "title": "Aylık değerlendirme", "note": "İyileşme görülüyor.", "author": "Dr. Kaya" }
  ],
  "notes": [
    { "date": "2026-11-26", "author": "Dr. Kaya", "text": "Germe egzersizine her gün devam edelim." }
  ],
  "treatments": [
    { "date": "2026-11-02", "title": "Botoks" }
  ]
}
```

### Alanlar

| Alan | Açıklama | Panelde kim girer |
|---|---|---|
| `child.affectedSide` | `left`, `right` ya da `both` | Doktor |
| `child.gmfcsLevel` | 1–5 | Doktor |
| `targets` | Her sonuç için hedef (aşağıdaki tablo). Girilmeyen sonuç "hedefte" sayılır | Doktor |
| `exercises[].exerciseId` | Egzersiz kütüphanesindeki id (bölüm 3) | Fizyoterapist |
| `exercises[].sets` | Set sayısı | Fizyoterapist |
| `exercises[].holdSeconds` / `reps` | Süreli egzersizde saniye, tekrarlıda tekrar sayısı (biri dolu, diğeri `null`) | Fizyoterapist |
| `exercises[].weekdays` | Hangi günler: 1 = Pazartesi … 7 = Pazar | Fizyoterapist |
| `exercises[].reminderTime` | Hatırlatma saati `"HH:mm"`, yoksa `null` | Fizyoterapist |
| `exercises[].note` | Bu çocuğa özel not, yoksa `null` | Fizyoterapist |
| `medications[].times` | Günlük saatler `"HH:mm"` | Doktor |
| `orthosis` | Ortez kullanılmıyorsa `null` | Doktor |
| `appointments[].date` | ISO 8601, saat dilimiyle | Klinik |
| `reports`, `notes` | Doktorun kendi yazdığı metin (çevrilmez) | Doktor |
| `treatments` | Gelişim grafiğinde işaretlenir (botoks, yeni ortez, alçı…) | Doktor |

### Hedef (`targets`) anahtarları

| Anahtar | Sonuç | Birim | İyi yön |
|---|---|---|---|
| `score` | Yürüyüş skoru | 0–100 | yüksek |
| `heel_left`, `heel_right` | Topuk basma oranı | % | yüksek |
| `knee_stance` | Basarken diz bükülmesi | derece | düşük |
| `pelvis_tilt` | Pelvisin öne eğimi | derece | düşük |
| `symmetry` | Sağ–sol adım süresi dengesi | % | yüksek |
| `speed` | Yürüme hızı | m/sn | yüksek |
| `scissor` | Bacak çaprazlanan adım sayısı | adım | düşük |
| `calf` | Baldır kası sertliği | 0 = düşük, 1 = orta, 2 = yüksek | düşük |
| `pci` | Yorulma değeri (fizyolojik maliyet indeksi) | atım/metre | düşük |
| `spo2_after` | Yürüyüş sonrası oksijen | % | yüksek |

---

## 2. Mobil → Web: Ebeveynin işaretledikleri

Doktor panelinde uyumun görünmesi için mobil şunları gönderir.

**Önerilen uç nokta:** `POST /api/mobile/adherence`

```json
{
  "date": "2026-11-30",
  "exercisesDone": ["calf_stretch", "heel_toe_rock"],
  "medicationsTaken": [{ "id": "med_vitd", "time": "09:00" }],
  "orthosisWorn": true
}
```

Bildirim açık/kapalı tercihleri sadece telefonda tutulur, sunucuya gitmez.

---

## 3. Egzersiz kütüphanesi

Fizyoterapist ekranındaki egzersiz listesi **aynı id'leri** kullanmalı. Adı, adımları ve uyarı metni mobilde üç dilde (TR/EN/AR) hazır. Yeni egzersiz eklenecekse id'si önce burada ve mobildeki kütüphanede (`mobile/lib/data/library/exercise_library.dart`) tanımlanır.

| id | Ad | Kategori |
|---|---|---|
| `calf_stretch` | Baldır germe | Germe |
| `hamstring_stretch` | Arka uyluk germe | Germe |
| `butterfly` | Kelebek germe | Germe |
| `heel_toe_rock` | Topuk-parmak sallanma | Denge |
| `single_leg` | Tek ayak üstünde durma | Denge |
| `sit_to_stand` | Sandalyeden kalkma | Güçlendirme |
| `bridge` | Köprü | Güçlendirme |

---

## 4. Cihaz/Sunucu → Mobil: Ölçüm seansı

Raspberry Pi'nin işleyip sunucuya gönderdiği her ölçüm. Mobil ham sensör verisi almaz, sadece bu özeti alır. Eğriler adım döngüsünün %0–100'ü için **101 nokta**dır ve tüm adımların ortalamasıdır.

**Önerilen uç nokta:** `GET /api/mobile/sessions` (eskiden yeniye liste)

```json
{
  "id": "s6",
  "date": "2026-11-26T10:15:00+03:00",
  "withOrthosis": true,
  "score": 72,
  "usedSteps": 142,
  "spatio": { "speedMps": 0.87, "cadenceSpm": 112, "stepLengthM": 0.42, "stepTimeLeftS": 0.58, "stepTimeRightS": 0.55 },
  "foot": {
    "left":  { "heelContactPct": 58, "initialContactShare": { "heel": 0.5, "flat": 0.2, "toe": 0.3 }, "loadSharePct": 46, "medialLoadPct": 58, "sensorPressure": [0.58, 0.35, 0.85, 0.4, 0.7] },
    "right": { "heelContactPct": 81, "initialContactShare": { "heel": 0.7, "flat": 0.17, "toe": 0.13 }, "loadSharePct": 54, "medialLoadPct": 55, "sensorPressure": [0.81, 0.4, 0.65, 0.45, 0.55] }
  },
  "knee": { "left": [101 sayı], "right": [101 sayı] },
  "hip":  { "left": [101 sayı], "right": [101 sayı] },
  "pelvis": { "anteriorTiltDeg": 16, "obliquityRangeDeg": 7 },
  "calfMuscle": {
    "left":  { "level": "medium", "envelopePct": [101 sayı], "earlyActivation": true },
    "right": { "level": "medium", "envelopePct": [101 sayı], "earlyActivation": true }
  },
  "scissor": { "events": 2, "minAnkleDistanceCm": 4.2 },
  "vitals": { "hrRestBpm": 92, "hrWalkBpm": 123, "spo2RestPct": 98, "spo2AfterPct": 97 }
}
```

| Alan | Sensör | Not |
|---|---|---|
| `foot.*.sensorPressure` | FSR | 0–1 arası, sırası: topuk, dış kenar, başparmak kökü, serçe parmak kökü, başparmak |
| `knee`, `hip`, `pelvis` | IMU | derece |
| `calfMuscle.level` | EMG | `low`, `medium`, `high` |
| `calfMuscle.envelopePct` | EMG | seans içinde normalize, % |
| `scissor` | ToF | eşik 5 cm |
| `vitals` | MAX30101/MAX32664 | yürüyüşten önce ve hemen sonra 1'er dakika |

Mobildeki karşılığı: `mobile/lib/data/models/gait_session.dart`.
