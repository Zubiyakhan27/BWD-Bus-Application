import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette of the welcome page (index.html) - unchanged from the website.
class W {
  static const background = Color(0xFFFFFDF8);
  static const brown = Color(0xFF963C2E);
  static const darkBrown = Color(0xFF2F211D);
  static const gold = Color(0xFFD99A25);
  static const border = Color(0xFFE4D6C5);
  static const white = Color(0xFFFFFFFF);
  static const subtitle = Color(0xFF5B4942);
  static const buttonHover = Color(0xFF7F3025);
}

/// Palette of every other page - unchanged from the website.
class C {
  static const bg = Color(0xFFFFFDF8);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFD8CDBB);
  static const text = Color(0xFF3E2723);
  static const muted = Color(0xFF8C8178);
  static const brand = Color(0xFF8B3A2E);
  static const brandLight = Color(0xFFFFF1EC);
  static const white = Color(0xFFFFFFFF);
  static const backHover = Color(0xFF7F3025);
  static const searchHover = Color(0xFF743026);
  static const disabledField = Color(0xFFF1ECE5);
  static const messageBg = Color(0xFFFFF7F2);
  static const optionDivider = Color(0xFFF0E8DD);
  static const routeGreen = Color(0xFF4CAF50);
}

Color alpha(Color c, double opacity) => c.withAlpha((opacity * 255).round());

String? _devanagari() => GoogleFonts.notoSansDevanagari().fontFamily;

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: false,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: C.brand).copyWith(
      primary: C.brand,
      surface: C.bg,
    ),
  );
  final fallback = <String>[
    if (_devanagari() != null) _devanagari()!,
    'Noto Sans Devanagari',
  ];
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: C.text,
      displayColor: C.text,
      fontFamilyFallback: fallback,
    ),
  );
}

/// Inter (+ Noto Sans Devanagari fallback) as used on the welcome page.
TextStyle welcomeStyle({
  required double size,
  required FontWeight weight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  ).copyWith(
    fontFamilyFallback: [
      if (_devanagari() != null) _devanagari()!,
      'Noto Sans Devanagari',
    ],
  );
}
