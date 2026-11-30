const _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// "26 Kasım" biçiminde tarih.
String formatDayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';
