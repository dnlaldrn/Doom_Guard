import 'package:flutter/material.dart';

/// Sodium Street: one sodium-amber ramp. Amber marks only after-bedtime time, today and
/// selection; the one alert colour is streetlight blue (the error roles), never amber.
const _night = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFFA62B),
  onPrimary: Color(0xFF2A1600),
  primaryContainer: Color(0xFF4A2E0A),
  onPrimaryContainer: Color(0xFFFFDDB3),
  secondary: Color(0xFF77706A), // daytime use, warm ash
  onSecondary: Color(0xFF120D09),
  secondaryContainer: Color(0xFF33251A),
  onSecondaryContainer: Color(0xFFF3E7D7),
  error: Color(0xFF8FBAFF),
  onError: Color(0xFF0A1A33),
  errorContainer: Color(0xFF15202F),
  onErrorContainer: Color(0xFFD6E4FF),
  surface: Color(0xFF120D09),
  onSurface: Color(0xFFF3E7D7),
  onSurfaceVariant: Color(0xFFB9AB99),
  surfaceContainerLowest: Color(0xFF0D0906),
  surfaceContainerLow: Color(0xFF1A130D),
  surfaceContainer: Color(0xFF22180F),
  surfaceContainerHigh: Color(0xFF2A1E14),
  surfaceContainerHighest: Color(0xFF33251A),
  outline: Color(0xFF948676),
  outlineVariant: Color(0xFF4A3626),
  inverseSurface: Color(0xFFF3E7D7),
  onInverseSurface: Color(0xFF2A1E14),
  inversePrimary: Color(0xFF9A4B00),
);

/// The same street by day: pale concrete, burnt-sodium ink.
const _day = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF9A4B00),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFFFDCBD),
  onPrimaryContainer: Color(0xFF351000),
  secondary: Color(0xFF857D75),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFE3DCD4),
  onSecondaryContainer: Color(0xFF1E1915),
  error: Color(0xFF2F5DA8),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFDCE6F7),
  onErrorContainer: Color(0xFF0E2A5C),
  surface: Color(0xFFF2F0ED),
  onSurface: Color(0xFF1E1915),
  onSurfaceVariant: Color(0xFF4F453C),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFECE9E5),
  surfaceContainer: Color(0xFFE6E2DD),
  surfaceContainerHigh: Color(0xFFDFDAD4),
  surfaceContainerHighest: Color(0xFFD6D0C9),
  outline: Color(0xFF675C52),
  outlineVariant: Color(0xFFC9C1B8),
  inverseSurface: Color(0xFF33291F),
  onInverseSurface: Color(0xFFF3E7D7),
  inversePrimary: Color(0xFFFFA62B),
);

const tabular = [FontFeature.tabularFigures()];

/// Primary actions without amber, which stays reserved for after-bedtime time, today and selection.
/// Ink by day; a dark tonal fill by night, since a near-white slab is the brightest thing on a night screen.
ButtonStyle inkButton(ColorScheme s) => s.brightness == Brightness.dark
    ? FilledButton.styleFrom(backgroundColor: s.secondaryContainer, foregroundColor: s.onSecondaryContainer)
    : FilledButton.styleFrom(backgroundColor: s.onSurface, foregroundColor: s.surface);

ThemeData sodiumTheme(Brightness b) {
  final s = b == Brightness.dark ? _night : _day;
  return ThemeData(
    colorScheme: s,
    scaffoldBackgroundColor: s.surface,
    appBarTheme: AppBarTheme(backgroundColor: s.surface, foregroundColor: s.onSurface, scrolledUnderElevation: 0),
    cardTheme: CardThemeData(
      elevation: 0,
      // By day, white cards lift off the concrete so tonal tiles and buttons stay visible on them.
      color: b == Brightness.dark ? s.surfaceContainer : s.surfaceContainerLowest,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    listTileTheme: ListTileThemeData(iconColor: s.onSurfaceVariant),
    dividerTheme: DividerThemeData(color: s.outlineVariant, space: 32),
  );
}
