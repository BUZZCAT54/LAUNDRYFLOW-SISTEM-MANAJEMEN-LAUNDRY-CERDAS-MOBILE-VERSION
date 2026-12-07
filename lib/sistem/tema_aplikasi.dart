import 'package:flutter/material.dart';

/// Token warna dan tema resmi Syaqil Laundry (diekspor dari FigCraft).
abstract final class SyaqilTokens {
  static const Color colorPrimary = Color(0xFF0A52E0);
  static const Color colorPrimaryDark = Color(0xFF063AA3);
  static const Color colorPrimarySoft = Color(0xFFE8F0FF);
  static const Color colorAccentLime = Color(0xFFD9F93D);
  static const Color colorInk = Color(0xFF0F172A);
  static const Color colorSlate = Color(0xFF475569);
  static const Color colorBg = Color(0xFFF4F7FC);
  static const Color colorWhite = Color(0xFFFFFFFF);
  static const Color colorBorder = Color(0xFFDCE5F2);

  static const Color colorAmberSoft = Color(0xFFFEF3C7);
  static const Color colorAmberInk = Color(0xFF92400E);
  static const Color colorGreenSoft = Color(0xFFDCFCE7);
  static const Color colorGreenInk = Color(0xFF166534);
  static const Color colorWhatsApp = Color(0xFF115E59);
  static const Color colorDanger = Color(0xFFDC2626);
  static const Color colorDangerSoft = Color(0xFFFEE2E2);
  static const Color colorInputFill = Color(0xFFF8FAFC);

  static const double largeScreenBreakpoint = 600.0;
  static const double maxContentWidth = 880.0;

  static ThemeData buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: colorPrimary,
      primary: colorPrimary,
      surface: colorWhite,
      onSurface: colorInk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: colorWhite,
        foregroundColor: colorInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorInk,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: colorBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorInputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: colorBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: colorBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: colorPrimary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorPrimary,
          foregroundColor: colorWhite,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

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
