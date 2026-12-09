import 'package:flutter/material.dart';

/// Estilo visual KUI. El acento y el modo de color son independientes.
enum KuiStyle { minimal, egirl, kawaii }

/// Modo de aparición independiente del estilo.
enum KuiMode { light, dark, system }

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
    secondary: style == KuiStyle.minimal
        ? const Color(0xFF687A58)
        : style == KuiStyle.egirl
            ? const Color(0xFFD43D78)
            : const Color(0xFF6E63A6),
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
    secondary: style == KuiStyle.minimal
        ? const Color(0xFFB7CAA1)
        : style == KuiStyle.egirl
            ? const Color(0xFFFF8DBB)
            : const Color(0xFFC7B9FF),
    background: const Color(0xFF121414),
    onBackground: const Color(0xFFE6E9E6),
    surface: const Color(0xFF1B1F1E),
    onSurface: const Color(0xFFE6E9E6),
    surfaceVariant: const Color(0xFF1B1F1E),
    onSurfaceVariant: const Color(0xFFB9C0BA),
  );
}

ThemeData kuiThemeData({
  KuiStyle style = KuiStyle.minimal,
  required bool dark,
  Color? accent,
  ColorScheme? colorScheme,
}) {
  final scheme = colorScheme ?? (dark
      ? kuiDarkScheme(style: style, accent: accent)
      : kuiLightScheme(style: style, accent: accent));
  final radius = kuiMetrics(style).radius;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.background,
    cardTheme: CardThemeData(
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      clipBehavior: Clip.antiAlias,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: true,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: scheme.surface,
      selectedItemColor: scheme.primary,
      unselectedItemColor: scheme.onSurfaceVariant,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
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