import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.blue,
    brightness: brightness,
  ).copyWith(
    primary: p.isDark ? Brand.blueHi : Brand.blue,
    secondary: p.macos,
    tertiary: p.android,
    error: p.down,
    surface: p.panel,
    onSurface: p.text,
    outline: p.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    splashFactory: NoSplash.splashFactory,
  );
  final text = base.textTheme.apply(bodyColor: p.text, displayColor: p.text);
  return base.copyWith(
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelSmall: text.labelSmall?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: p.text,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: p.text),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.panel.withValues(alpha: p.isDark ? .92 : .96),
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primary.withValues(alpha: .16),
      labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(letterSpacing: .2)),
      height: 68,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.transparent,
      indicatorColor: scheme.primary.withValues(alpha: .16),
      selectedIconTheme: IconThemeData(color: scheme.primary),
      unselectedIconTheme: IconThemeData(color: p.muted),
      selectedLabelTextStyle: text.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
      unselectedLabelTextStyle: text.labelMedium?.copyWith(color: p.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.panelHi,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.primary, width: 1.6)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: p.line),
      backgroundColor: p.panel,
      selectedColor: scheme.primary.withValues(alpha: .18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      showCheckmark: false,
    ),
    dividerTheme: DividerThemeData(color: p.line, space: 1),
    listTileTheme: ListTileThemeData(iconColor: p.muted),
  );
}
