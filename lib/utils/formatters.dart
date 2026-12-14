/// Pomoćne funkcije za prikaz datuma, vremena i cena na srpskom
class Formatters {
  Formatters._();

  static const List<String> _days = ['pon', 'uto', 'sre', 'čet', 'pet', 'sub', 'ned'];
  static const List<String> _months = [
    'jan', 'feb', 'mar', 'apr', 'maj', 'jun',
    'jul', 'avg', 'sep', 'okt', 'nov', 'dec',
  ];

  /// Kako se datum prikazuje - dan, mesec, godina
  static String date(DateTime d) {
    return '${_days[d.weekday - 1]}, ${d.day}. ${_months[d.month - 1]} ${d.year}.';
  }

  /// Kratki naziv dana
  static String dayShort(DateTime d) => _days[d.weekday - 1];

  /// Kratki naziv meseca
  static String monthShort(DateTime d) => _months[d.month - 1];

  /// Vreme u formatu "hh:mm"
  static String time(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Cena
  static String price(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return '${buffer.toString()} RSD';
  }

  /// Konverzija dinara u evre za PayPal
  static const double rsdPerEur = 117.2;

  static String eur(int rsd) => '€${(rsd / rsdPerEur).toStringAsFixed(2)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
