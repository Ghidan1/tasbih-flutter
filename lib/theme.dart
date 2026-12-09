import 'package:flutter/material.dart';

/// The three sunset moods — palettes copied exactly from the Kotlin Tasbih
/// (Theme.kt): same hex values, same roles.
enum SunsetTheme { orange, violet, night }

class ThemePalette {
  const ThemePalette({
    required this.gradient,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.muted,
    required this.gold,
    required this.goldLight,
    required this.accent,
    required this.accent2,
    required this.orb,
    required this.orbGlow,
    required this.isNight,
  });

  final List<Color> gradient;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color muted;
  final Color gold;
  final Color goldLight;
  final Color accent;
  final Color accent2;
  final Color orb; // sun disc (moon in the night theme)
  final Color orbGlow;
  final bool isNight;
}

const orangePalette = ThemePalette(
  gradient: [Color(0xFF1E1836), Color(0xFF33224F), Color(0xFF57284A)],
  background: Color(0xFF1E1836),
  surface: Color(0xFF2B2350),
  surfaceAlt: Color(0xFF3A2E63),
  border: Color(0xFF4C3F78),
  muted: Color(0xFFC9BFD9),
  gold: Color(0xFFFBBF24),
  goldLight: Color(0xFFFCD34D),
  accent: Color(0xFFF97316),
  accent2: Color(0xFFEC4899),
  orb: Color(0xFFFDBA45),
  orbGlow: Color(0xFFF97316),
  isNight: false,
);

const violetPalette = ThemePalette(
  gradient: [Color(0xFF160F2B), Color(0xFF2B1847), Color(0xFF4A2158)],
  background: Color(0xFF160F2B),
  surface: Color(0xFF2A1E4E),
  surfaceAlt: Color(0xFF3B2A66),
  border: Color(0xFF4E3D80),
  muted: Color(0xFFC9B8E0),
  gold: Color(0xFFFFC94D),
  goldLight: Color(0xFFFFE08A),
  accent: Color(0xFFC084FC),
  accent2: Color(0xFFF472B6),
  orb: Color(0xFFF472B6),
  orbGlow: Color(0xFFEC4899),
  isNight: false,
);

const nightPalette = ThemePalette(
  gradient: [Color(0xFF0A0F24), Color(0xFF101736), Color(0xFF1A2547)],
  background: Color(0xFF0A0F24),
  surface: Color(0xFF1B2342),
  surfaceAlt: Color(0xFF26305A),
  border: Color(0xFF36457A),
  muted: Color(0xFFAAB4D6),
  gold: Color(0xFFFBBF24),
  goldLight: Color(0xFFFDE68A),
  accent: Color(0xFF818CF8),
  accent2: Color(0xFFA78BFA),
  orb: Color(0xFFEDE9FE),
  orbGlow: Color(0xFFA5B4FC),
  isNight: true,
);

const palettes = <SunsetTheme, ThemePalette>{
  SunsetTheme.orange: orangePalette,
  SunsetTheme.violet: violetPalette,
  SunsetTheme.night: nightPalette,
};

const themeNames = <SunsetTheme, String>{
  SunsetTheme.orange: 'غروب برتقالي',
  SunsetTheme.violet: 'شفق بنفسجي',
  SunsetTheme.night: 'ليل بنجوم',
};

const warmWhite = Color(0xFFF5EFE6);
