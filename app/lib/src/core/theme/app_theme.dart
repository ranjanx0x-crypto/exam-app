import 'package:material_ui/material_ui.dart';

/// Chakiri Sathi brand: royal blue + gold (owner's logo, 2026-12-14).
abstract final class Brand {
  static const blue = Color(0xFF0B3A8C);
  static const blueDeep = Color(0xFF07275F);
  static const blueSoft = Color(0xFFE7EEFB);
  static const gold = Color(0xFFF6B91A);
  static const goldSoft = Color(0xFFFFF3D1);
  static const onGold = Color(0xFF3A2700);

  /// Tile tints for quick actions / note sections: (background, foreground).
  static const tiles = <(Color, Color)>[
    (Color(0xFFE7EEFB), Color(0xFF0B3A8C)), // blue
    (Color(0xFFFFF3D1), Color(0xFF8A5A00)), // gold
    (Color(0xFFF1E7FB), Color(0xFF6A2C91)), // violet
    (Color(0xFFFDE8E3), Color(0xFFA3361C)), // coral
    (Color(0xFFE3F4EF), Color(0xFF0F6B57)), // teal
    (Color(0xFFEAF3DE), Color(0xFF3B6D11)), // green
  ];

  /// Tile colour for text and lines on a card: the pale shade in dark mode,
  /// where the strong one can hardly be read.
  static Color tileInk(BuildContext context, int tint) {
    final (pale, strong) = tiles[tint % tiles.length];
    return Theme.of(context).brightness == Brightness.dark ? pale : strong;
  }
}

abstract final class AppTheme {
  static const seed = Brand.blue;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness)
        .copyWith(
          primary: dark ? const Color(0xFFAFC6FF) : Brand.blue,
          onPrimary: dark ? Brand.blueDeep : Colors.white,
          secondary: Brand.gold,
          onSecondary: Brand.onGold,
          secondaryContainer: dark ? const Color(0xFF5A4300) : Brand.goldSoft,
          onSecondaryContainer: dark ? Brand.goldSoft : Brand.onGold,
          surface: dark ? const Color(0xFF10141C) : const Color(0xFFF7F8FC),
        );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: dark ? const Color(0xFF1A2130) : Colors.white,
        shape: shape.copyWith(
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .6)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        showCheckmark: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: scheme.secondaryContainer,
        backgroundColor: dark ? const Color(0xFF151B27) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
