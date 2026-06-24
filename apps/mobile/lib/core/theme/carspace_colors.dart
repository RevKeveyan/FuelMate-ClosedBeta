import 'package:flutter/material.dart';

class CarSpaceColors {
  const CarSpaceColors({
    required this.app,
    required this.card,
    required this.ink,
    required this.sub,
    required this.line,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.stale,
    required this.amber,
    required this.mapBg,
    required this.road,
    required this.roadCase,
    required this.water,
    required this.park,
    required this.shadow,
    required this.chip,
    required this.sheet,
    required this.grab,
    required this.field,
    required this.error,
    required this.errorBg,
    required this.glow,
    required this.fav,
    required this.ring,
    required this.off,
    required this.isDark,
  });

  final Color app;
  final Color card;
  final Color ink;
  final Color sub;
  final Color line;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;
  final Color stale;
  final Color amber;
  final Color mapBg;
  final Color road;
  final Color roadCase;
  final Color water;
  final Color park;
  final Color shadow;
  final Color chip;
  final Color sheet;
  final Color grab;
  final Color field;
  final Color error;
  final Color errorBg;
  final Color glow;
  final Color fav;
  final Color ring;
  final Color off;
  final bool isDark;

  static const light = CarSpaceColors(
    app: Color(0xFFF4F6F2),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF15244C),
    sub: Color(0xFF6B7589),
    line: Color(0xFFE6E9E2),
    primary: Color(0xFF1B7F5C),
    primaryContainer: Color(0xFFDCEFE6),
    onPrimaryContainer: Color(0xFF0E5A3F),
    accent: Color(0xFF1F6FB5),
    stale: Color(0xFFC2410C),
    amber: Color(0xFFE0A21A),
    mapBg: Color(0xFFE8EBE3),
    road: Color(0xFFFFFFFF),
    roadCase: Color(0xFFD7DCCF),
    water: Color(0xFFAFD7EA),
    park: Color(0xFFCDE3BD),
    shadow: Color(0x24141E28),
    chip: Color(0xFFFFFFFF),
    sheet: Color(0xFFFFFFFF),
    grab: Color(0xFFD2D7CD),
    field: Color(0xFFFFFFFF),
    error: Color(0xFFC2410C),
    errorBg: Color(0xFFFBE6DC),
    glow: Color(0x291B7F5C),
    fav: Color(0xFFD8453A),
    ring: Color(0xFFE6E9E2),
    off: Color(0xFFD2D7CD),
    isDark: false,
  );

  static const dark = CarSpaceColors(
    app: Color(0xFF0C1421),
    card: Color(0xFF162338),
    ink: Color(0xFFE8EEF5),
    sub: Color(0xFF93A2B7),
    line: Color(0xFF243349),
    primary: Color(0xFF34BE86),
    primaryContainer: Color(0xFF163A2C),
    onPrimaryContainer: Color(0xFF7FE0B6),
    accent: Color(0xFF54A8E2),
    stale: Color(0xFFF0824A),
    amber: Color(0xFFE9B24A),
    mapBg: Color(0xFF0B1420),
    road: Color(0xFF2A3B52),
    roadCase: Color(0xFF18253A),
    water: Color(0xFF123246),
    park: Color(0xFF13311F),
    shadow: Color(0x73000000),
    chip: Color(0xFF162338),
    sheet: Color(0xFF101B2C),
    grab: Color(0xFF33425A),
    field: Color(0xFF12203A),
    error: Color(0xFFF0824A),
    errorBg: Color(0xFF3A2018),
    glow: Color(0x2E34BE86),
    fav: Color(0xFFF0726A),
    ring: Color(0xFF21324B),
    off: Color(0xFF33425A),
    isDark: true,
  );

  static CarSpaceColors of(BuildContext context) {
    return Theme.of(context).extension<CarSpaceThemeExtension>()?.colors ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }
}

class CarSpaceThemeExtension extends ThemeExtension<CarSpaceThemeExtension> {
  const CarSpaceThemeExtension({required this.colors});

  final CarSpaceColors colors;

  @override
  CarSpaceThemeExtension copyWith({CarSpaceColors? colors}) {
    return CarSpaceThemeExtension(colors: colors ?? this.colors);
  }

  @override
  CarSpaceThemeExtension lerp(CarSpaceThemeExtension? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
