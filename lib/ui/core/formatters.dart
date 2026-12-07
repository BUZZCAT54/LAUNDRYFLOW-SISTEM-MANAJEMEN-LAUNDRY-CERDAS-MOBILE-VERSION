const List<String> _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _dayShort = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buf.write('.');
    }
    buf.write(digits[i]);
  }
  return '${isNegative ? '-' : ''}Rp $buf';
}

String formatWeight(double weight, String unit) {
  final formatted = weight == weight.roundToDouble()
      ? weight.toInt().toString()
      : weight.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return '$formatted $unit';
}

String formatShortDateTime(DateTime dt) {
  final dayName = _dayShort[dt.weekday - 1];
  final monthName = _monthShort[dt.month - 1];
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$dayName, ${dt.day} $monthName • $hh:$mm';
}

String formatFullDateTime(DateTime dt) {
  final monthName = _monthShort[dt.month - 1];
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} $monthName ${dt.year}, $hh:$mm WIB';
}

bool isSameCalendarDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
