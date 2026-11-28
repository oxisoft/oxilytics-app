import 'package:material_ui/material_ui.dart';

/// Design tokens. OxiSoft palette: electric blue first, magenta and orange as
/// accents, acid green only for "ok / up". No cyan or teal anywhere.
class Brand {
  static const blue = Color(0xFF2F6BFF);
  static const blueHi = Color(0xFF5B8CFF);
  static const violet = Color(0xFF8B5CFF);
  static const magenta = Color(0xFFFF2BD6);
  static const orange = Color(0xFFFF8A1F);
  static const red = Color(0xFFFF2A3D);
  static const green = Color(0xFF39FF14);
  static const greenDeep = Color(0xFF1FA80A);
  static const amber = Color(0xFFFFC400);
}

/// Colours that change between light and dark, read through
/// `Theme.of(context).extension<Palette>()!` (see [PaletteX]).
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.bgGlow,
    required this.panel,
    required this.panelHi,
    required this.line,
    required this.text,
    required this.muted,
    required this.ios,
    required this.macos,
    required this.android,
    required this.up,
    required this.down,
    required this.heroA,
    required this.heroB,
    required this.isDark,
  });

  final Color bg, bgGlow, panel, panelHi, line, text, muted;
  final Color ios, macos, android, up, down, heroA, heroB;
  final bool isDark;

  static const dark = Palette(
    bg: Color(0xFF06070C),
    bgGlow: Color(0x402F6BFF),
    panel: Color(0xFF0D0F18),
    panelHi: Color(0xFF141828),
    line: Color(0xFF1F2436),
    text: Color(0xFFE4E8F4),
    muted: Color(0xFF8A91A8),
    ios: Brand.blueHi,
    macos: Brand.magenta,
    android: Brand.orange,
    up: Brand.green,
    down: Brand.red,
    heroA: Brand.blueHi,
    heroB: Brand.magenta,
    isDark: true,
  );

  static const light = Palette(
    bg: Color(0xFFF3F5FB),
    bgGlow: Color(0x262F6BFF),
    panel: Color(0xFFFFFFFF),
    panelHi: Color(0xFFF7F8FD),
    line: Color(0xFFE2E6F2),
    text: Color(0xFF0E1222),
    muted: Color(0xFF5E6683),
    ios: Brand.blue,
    macos: Color(0xFFD01AAE),
    android: Color(0xFFE5700A),
    up: Brand.greenDeep,
    down: Color(0xFFE0142A),
    heroA: Brand.blue,
    heroB: Color(0xFFD01AAE),
    isDark: false,
  );

  Color forPlatform(String p) => switch (p) {
        'ios' => ios,
        'macos' => macos,
        'android' => android,
        _ => muted,
      };

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) =>
      other is Palette && t > .5 ? other : this;
}

extension PaletteX on BuildContext {
  Palette get pal => Theme.of(this).extension<Palette>()!;
}
