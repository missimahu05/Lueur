import 'package:flutter/material.dart';

enum MotivationPillar {
  mental,
  sport,
  productivity,
  habits,
}

extension MotivationPillarX on MotivationPillar {
  String get key => name;

  String get label {
    switch (this) {
      case MotivationPillar.mental:
        return 'Mental & Clarté';
      case MotivationPillar.sport:
        return 'Sport & Santé';
      case MotivationPillar.productivity:
        return 'Focus & Travail';
      case MotivationPillar.habits:
        return 'Habitudes & Discipline';
    }
  }

  String get shortLabel {
    switch (this) {
      case MotivationPillar.mental:
        return 'Mental';
      case MotivationPillar.sport:
        return 'Corps';
      case MotivationPillar.productivity:
        return 'Focus';
      case MotivationPillar.habits:
        return 'Habitudes';
    }
  }

  IconData get icon {
    switch (this) {
      case MotivationPillar.mental:
        return Icons.self_improvement_outlined;
      case MotivationPillar.sport:
        return Icons.directions_run_rounded;
      case MotivationPillar.productivity:
        return Icons.timelapse_rounded;
      case MotivationPillar.habits:
        return Icons.check_circle_outline_rounded;
    }
  }

  Color get color {
    switch (this) {
      case MotivationPillar.mental:
        return const Color(0xFF476C80);
      case MotivationPillar.sport:
        return const Color(0xFF3E7A5E);
      case MotivationPillar.productivity:
        return const Color(0xFFC2592B);
      case MotivationPillar.habits:
        return const Color(0xFFA8782B);
    }
  }

  static MotivationPillar fromKey(String? key) {
    return MotivationPillar.values.firstWhere(
      (e) => e.name == key,
      orElse: () => MotivationPillar.mental,
    );
  }
}

class WidgetPalette {
  final String id;
  final String name;
  final String seasonTag;
  final Color background;
  final Color surface;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const WidgetPalette({
    required this.id,
    required this.name,
    required this.seasonTag,
    required this.background,
    required this.surface,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });
}

/// Semantic color extension for Lueur's editorial light & dark surfaces.
@immutable
class LueurColors extends ThemeExtension<LueurColors> {
  final Color canvas;
  final Color surface;
  final Color surfaceMuted;
  final Color hairline;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color accent;
  final Color onAccent;

  const LueurColors({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.hairline,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.accent,
    required this.onAccent,
  });

  static const light = LueurColors(
    canvas: Color(0xFFF6F2EB),
    surface: Color(0xFFFFFEFC),
    surfaceMuted: Color(0xFFEDE7DC),
    hairline: Color(0xFFE4DDD1),
    ink: Color(0xFF191714),
    inkMuted: Color(0xFF615B52),
    inkSubtle: Color(0xFF8C8479),
    accent: Color(0xFFC2592B),
    onAccent: Color(0xFFFFFEFC),
  );

  static const dark = LueurColors(
    canvas: Color(0xFF11100E),
    surface: Color(0xFF1B1917),
    surfaceMuted: Color(0xFF262320),
    hairline: Color(0xFF2E2A26),
    ink: Color(0xFFF5F1EA),
    inkMuted: Color(0xFFA29B90),
    inkSubtle: Color(0xFF736C62),
    accent: Color(0xFFDF7D4E),
    onAccent: Color(0xFF12100E),
  );

  @override
  LueurColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? hairline,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? accent,
    Color? onAccent,
  }) {
    return LueurColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      hairline: hairline ?? this.hairline,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  LueurColors lerp(ThemeExtension<LueurColors>? other, double t) {
    if (other is! LueurColors) return this;
    return LueurColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

extension LueurThemeContext on BuildContext {
  LueurColors get lueur =>
      Theme.of(this).extension<LueurColors>() ?? LueurColors.light;
}

class MomentumTheme {
  static const String fontSerif = 'Lora';
  static const String fontSans = 'PlusJakartaSans';
  static const String fontMono = 'JetBrainsMono';

  // Legacy constants preserved for semantic pillar highlights
  static const Color terracotta = Color(0xFFC2592B);
  static const Color sage = Color(0xFF3E7A5E);
  static const Color ochre = Color(0xFFA8782B);
  static const Color slateBlue = Color(0xFF476C80);

  static const List<WidgetPalette> widgetPalettes = [
    WidgetPalette(
      id: 'ivory_editorial',
      name: 'Papier Ivoire',
      seasonTag: 'Éditorial',
      background: Color(0xFFF6F2EB),
      surface: Color(0xFFEBE4D7),
      accent: Color(0xFFC2592B),
      textPrimary: Color(0xFF191714),
      textSecondary: Color(0xFF615B52),
    ),
    WidgetPalette(
      id: 'obsidian_copper',
      name: 'Encre & Cuivre',
      seasonTag: 'Signature',
      background: Color(0xFF161412),
      surface: Color(0xFF24211E),
      accent: Color(0xFFDF7D4E),
      textPrimary: Color(0xFFF5F1EA),
      textSecondary: Color(0xFFA29B90),
    ),
    WidgetPalette(
      id: 'forest_pine',
      name: 'Pin Boréal',
      seasonTag: 'Printemps',
      background: Color(0xFF16221D),
      surface: Color(0xFF21322B),
      accent: Color(0xFF6FB594),
      textPrimary: Color(0xFFF2F6F3),
      textSecondary: Color(0xFF9EB4A9),
    ),
    WidgetPalette(
      id: 'sahara_sand',
      name: 'Lin & Argile',
      seasonTag: 'Été',
      background: Color(0xFFEFE6D8),
      surface: Color(0xFFE2D6C3),
      accent: Color(0xFFA4632C),
      textPrimary: Color(0xFF231C15),
      textSecondary: Color(0xFF6B5D4D),
    ),
    WidgetPalette(
      id: 'autumn_cedar',
      name: 'Cèdre Chaud',
      seasonTag: 'Automne',
      background: Color(0xFF231815),
      surface: Color(0xFF332420),
      accent: Color(0xFFE08862),
      textPrimary: Color(0xFFFAF3EF),
      textSecondary: Color(0xFFC1A69B),
    ),
    WidgetPalette(
      id: 'nordic_frost',
      name: 'Brume Nordique',
      seasonTag: 'Hiver',
      background: Color(0xFFEBF0F4),
      surface: Color(0xFFDCE4EC),
      accent: Color(0xFF3C637D),
      textPrimary: Color(0xFF151E26),
      textSecondary: Color(0xFF566675),
    ),
  ];

  static WidgetPalette paletteById(String id) {
    return widgetPalettes.firstWhere(
      (p) => p.id == id,
      orElse: () => widgetPalettes.first,
    );
  }

  static String fontFamilyFor(String styleKey) {
    switch (styleKey) {
      case 'serif':
        return fontSerif;
      case 'mono':
        return fontMono;
      case 'sans':
      default:
        return fontSans;
    }
  }

  static TextStyle displayTitle(BuildContext context, {double size = 30}) {
    return TextStyle(
      fontFamily: fontSerif,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.6,
      height: 1.15,
      color: context.lueur.ink,
    );
  }

  static TextStyle sectionTitle(BuildContext context, {double size = 18}) {
    return TextStyle(
      fontFamily: fontSerif,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      color: context.lueur.ink,
    );
  }

  static TextStyle monoStat(
    BuildContext context, {
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: fontMono,
      fontSize: size,
      fontWeight: weight,
      color: color ?? context.lueur.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData lightTheme() => _buildTheme(Brightness.light, LueurColors.light);

  static ThemeData darkTheme() => _buildTheme(Brightness.dark, LueurColors.dark);

  static ThemeData _buildTheme(Brightness brightness, LueurColors tokens) {
    final isDark = brightness == Brightness.dark;
    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: sage,
      onSecondary: Colors.white,
      tertiary: ochre,
      onTertiary: Colors.white,
      error: const Color(0xFFC24A42),
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.ink,
      outline: tokens.hairline,
      outlineVariant: tokens.hairline,
      surfaceContainerHighest: tokens.surfaceMuted,
    );

    return base.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: tokens.canvas,
      colorScheme: colorScheme,
      extensions: [tokens],
      textTheme: base.textTheme.apply(
        fontFamily: fontSans,
        bodyColor: tokens.ink,
        displayColor: tokens.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontSerif,
          color: tokens.ink,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: tokens.hairline, width: 0.75),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.ink,
          foregroundColor: tokens.canvas,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontSans,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: tokens.onAccent,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontSans,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.ink,
          side: BorderSide(color: tokens.hairline, width: 1),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontSans,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accent,
          textStyle: const TextStyle(
            fontFamily: fontSans,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceMuted.withValues(alpha: 0.65),
        hintStyle: TextStyle(color: tokens.inkSubtle, fontSize: 14.5),
        labelStyle: TextStyle(color: tokens.inkMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.accent, width: 1.4),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.accent,
        inactiveTrackColor: tokens.surfaceMuted,
        thumbColor: tokens.accent,
        overlayColor: tokens.accent.withValues(alpha: 0.12),
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.onAccent;
          return tokens.inkSubtle;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return tokens.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.ink,
        contentTextStyle: TextStyle(
          fontFamily: fontSans,
          color: tokens.canvas,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 0.75,
        space: 1,
      ),
    );
  }
}
