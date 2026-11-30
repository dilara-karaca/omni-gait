const _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// "26 Kasım" biçiminde tarih.
String formatDayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// "26 Kas" biçiminde kısa tarih (grafik eksenleri için).
String formatDayMonthShort(DateTime d) =>
    '${d.day} ${_months[d.month - 1].substring(0, 3)}';

/// "26 Kasım 2026" biçiminde tarih.
String formatFullDate(DateTime d) => '${formatDayMonth(d)} ${d.year}';
