import 'package:flutter/material.dart';

/// Estilo visual KUI. El acento y el modo de color son independientes.
enum KuiStyle { minimal, egirl, kawaii }

/// Modo de aparición independiente del estilo.
enum KuiMode { light, dark, system }

/// Fuente de acento seleccionada por el usuario.
enum KuiAccentMode { theme, manual, materialYou }

extension KuiStyleLabel on KuiStyle {
  String get label => switch (this) {
        KuiStyle.minimal => 'Minimalista',
        KuiStyle.egirl => 'E-girl',
        KuiStyle.kawaii => 'Kawaii',
      };
}

extension KuiModeLabel on KuiMode {
  String get label => switch (this) {
        KuiMode.light => 'Claro',
        KuiMode.dark => 'Oscuro',
        KuiMode.system => 'Sistema',
      };
}

extension KuiAccentModeLabel on KuiAccentMode {
  String get label => switch (this) {
        KuiAccentMode.theme => 'Del tema',
        KuiAccentMode.manual => 'Personalizado',
        KuiAccentMode.materialYou => 'Material You',
      };
}

/// Métricas compartidas por los tres estilos.
@immutable
class KuiMetrics {
  const KuiMetrics(this.radius, this.stroke, this.motionScale);

  final double radius;
  final double stroke;
  final double motionScale;
}

KuiMetrics kuiMetrics(KuiStyle style) => switch (style) {
      KuiStyle.minimal => const KuiMetrics(12, 1, 1),
      KuiStyle.egirl => const KuiMetrics(8, 2, 1),
      KuiStyle.kawaii => const KuiMetrics(24, 1, 0.85),
    };

const double kuiTouchTarget = 48;

Color _onFor(Color primary) =>
    primary.computeLuminance() > 0.179 ? Colors.black : Colors.white;

ColorScheme kuiLightScheme({KuiStyle style = KuiStyle.minimal, Color? accent}) {
  final seed = switch (style) {
    KuiStyle.minimal => const Color(0xFF315C55),
    KuiStyle.egirl => const Color(0xFF7A2C91),
    KuiStyle.kawaii => const Color(0xFFB04775),
  };
  final base = ColorScheme.fromSeed(seedColor: accent ?? seed, brightness: Brightness.light);
  final primary = accent ?? seed;
  return base.copyWith(
    primary: primary,
    onPrimary: _onFor(primary),
    secondary: switch (style) {
      KuiStyle.minimal => const Color(0xFF687A58),
      KuiStyle.egirl => const Color(0xFFD43D78),
      KuiStyle.kawaii => const Color(0xFF6E63A6),
    },
    tertiary: switch (style) {
      KuiStyle.minimal => const Color(0xFF8E7CC3),
      KuiStyle.egirl => const Color(0xFF7B5EA7),
      KuiStyle.kawaii => const Color(0xFFC97B4A),
    },
    background: const Color(0xFFFAFAF7),
    onBackground: const Color(0xFF1B1D1B),
    surface: Colors.white,
    onSurface: const Color(0xFF1B1D1B),
    surfaceVariant: Colors.white,
    onSurfaceVariant: const Color(0xFF4A4D48),
  );
}

ColorScheme kuiDarkScheme({KuiStyle style = KuiStyle.minimal, Color? accent}) {
  final seed = switch (style) {
    KuiStyle.minimal => const Color(0xFF9DD5C8),
    KuiStyle.egirl => const Color(0xFFE7A8FF),
    KuiStyle.kawaii => const Color(0xFFFFB0CF),
  };
  final base = ColorScheme.fromSeed(seedColor: accent ?? seed, brightness: Brightness.dark);
  final primary = accent ?? seed;
  return base.copyWith(
    primary: primary,
    onPrimary: _onFor(primary),
    secondary: switch (style) {
      KuiStyle.minimal => const Color(0xFFB7CAA1),
      KuiStyle.egirl => const Color(0xFFFF8DBB),
      KuiStyle.kawaii => const Color(0xFFC7B9FF),
    },
    tertiary: switch (style) {
      KuiStyle.minimal => const Color(0xFFC9B8E8),
      KuiStyle.egirl => const Color(0xFFB8A6F0),
      KuiStyle.kawaii => const Color(0xFFFFD2A8),
    },
    background: const Color(0xFF121414),
    onBackground: const Color(0xFFE6E9E6),
    surface: const Color(0xFF1B1F1E),
    onSurface: const Color(0xFFE6E9E6),
    surfaceVariant: const Color(0xFF1B1F1E),
    onSurfaceVariant: const Color(0xFFB9C0BA),
  );
}

/// Paleta completa de un estilo KUI para un modelo de color concreto.
@immutable
class KuiThemeDefinition {
  const KuiThemeDefinition({
    required this.style,
    required this.name,
    required this.description,
    required this.light,
    required this.dark,
    this.fontFamily,
  });

  final KuiStyle style;
  final String name;
  final String description;
  final ColorScheme light;
  final ColorScheme dark;
  final String? fontFamily;

  ColorScheme forMode(KuiMode mode, Brightness? platformBrightness) {
    if (mode == KuiMode.light) return light;
    if (mode == KuiMode.dark) return dark;
    final system = platformBrightness ?? Brightness.light;
    return system == Brightness.dark ? dark : light;
  }

  ColorScheme scheme(KuiAccentMode accentMode, Color? accent, Brightness brightness) {
    final base = forMode(KuiMode.system, brightness);
    if (accentMode == KuiAccentMode.manual && accent != null) {
      final onPrimary = _onFor(accent);
      return base.copyWith(
        primary: accent,
        onPrimary: onPrimary,
        primaryContainer: accent.withAlpha(0x33),
        onPrimaryContainer: _onFor(accent),
      );
    }
    return base;
  }

  KuiMetrics get metrics => kuiMetrics(style);
}

/// Los tres estilos KUI con paletas claras y oscuras completas.
class KuiThemeDefinitions {
  const KuiThemeDefinitions._();

  static final Map<KuiStyle, KuiThemeDefinition> all = {
    KuiStyle.minimal: KuiThemeDefinition(
      style: KuiStyle.minimal,
      name: 'Minimalista',
      description: 'Superficies sobrias, radios amplios y tipografía neutra.',
      light: kuiLightScheme(style: KuiStyle.minimal),
      dark: kuiDarkScheme(style: KuiStyle.minimal),
      fontFamily: null,
    ),
    KuiStyle.egirl: KuiThemeDefinition(
      style: KuiStyle.egirl,
      name: 'E-girl',
      description: 'Contornos marcados, acentos pink y composición con personalidad.',
      light: kuiLightScheme(style: KuiStyle.egirl),
      dark: kuiDarkScheme(style: KuiStyle.egirl),
      fontFamily: null,
    ),
    KuiStyle.kawaii: KuiThemeDefinition(
      style: KuiStyle.kawaii,
      name: 'Kawaii',
      description: 'Superficies suaves, radios generosos y acentos pastel.',
      light: kuiLightScheme(style: KuiStyle.kawaii),
      dark: kuiDarkScheme(style: KuiStyle.kawaii),
      fontFamily: null,
    ),
  };

  static KuiThemeDefinition of(KuiStyle style) => all[style] ?? all[KuiStyle.minimal]!;

  static KuiThemeDefinition byName(String name) {
    for (final definition in all.values) {
      if (definition.name == name) return definition;
    }
    return of(KuiStyle.minimal);
  }
}

ThemeData kuiThemeData({
  KuiStyle style = KuiStyle.minimal,
  required bool dark,
  Color? accent,
  ColorScheme? colorScheme,
  String? fontFamily,
  bool highContrast = false,
}) {
  final definition = KuiThemeDefinitions.of(style);
  final resolved = colorScheme ??
      (dark ? definition.dark : definition.light).copyWith(
        primary: accent ?? (dark ? definition.dark.primary : definition.light.primary),
      );
  final finalScheme = highContrast ? _highContrast(resolved) : resolved;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: finalScheme,
    scaffoldBackgroundColor: finalScheme.background,
    appBarTheme: AppBarTheme(
      backgroundColor: finalScheme.surface,
      foregroundColor: finalScheme.onSurface,
      centerTitle: true,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: finalScheme.surface,
      selectedItemColor: finalScheme.primary,
      unselectedItemColor: finalScheme.onSurfaceVariant,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: finalScheme.primary,
      foregroundColor: finalScheme.onPrimary,
    ),
  );
  if (fontFamily == null) return base;
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: fontFamily),
  );
}

ColorScheme _highContrast(ColorScheme scheme) {
  final dark = scheme.brightness == Brightness.dark;
  final surface = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  final onSurface = dark ? Colors.white : Colors.black;
  return scheme.copyWith(
    primary: scheme.primary,
    onPrimary: _onFor(scheme.primary),
    background: surface,
    onBackground: onSurface,
    surface: surface,
    onSurface: onSurface,
    surfaceVariant: dark ? const Color(0xFF1A1A1A) : const Color(0xFFF2F2F2),
    onSurfaceVariant: dark ? Colors.white : const Color(0xFF1A1A1A),
    outline: dark ? Colors.white70 : Colors.black54,
    outlineVariant: dark ? Colors.white24 : Colors.black26,
  );
}

/// Tema KUI para MaterialApp o para un subárbol que necesite el esquema actual.
class KuiTheme extends StatelessWidget {
  const KuiTheme({
    super.key,
    this.style = KuiStyle.minimal,
    this.mode = KuiMode.system,
    this.accent,
    this.colorScheme,
    required this.child,
  });

  final KuiStyle style;
  final KuiMode mode;
  final Color? accent;
  final ColorScheme? colorScheme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.maybeOf(context)?.platformBrightness ?? Brightness.light;
    final dark = switch (mode) {
      KuiMode.light => false,
      KuiMode.dark => true,
      KuiMode.system => brightness == Brightness.dark,
    };
    return Theme(
      data: kuiThemeData(
        style: style,
        dark: dark,
        accent: accent,
        colorScheme: colorScheme,
      ),
      child: child,
    );
  }
}