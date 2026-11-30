/// Türkçe ondalık biçimi: 0.78 → "0,78".
String fmtNum(double v, [int digits = 1]) =>
    v.toStringAsFixed(digits).replaceAll('.', ',');
