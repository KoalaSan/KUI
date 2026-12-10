import 'package:flutter/material.dart';

import 'kui_settings_models.dart';
import 'kui_settings_profile.dart';
import 'kui_settings_controller.dart';
import '../kui_theme.dart';

/// Resuelve el esquema de color efectivo: tema + acento + Material You.
ColorScheme kuiResolveColorScheme(
  KuiSettings settings, {
  Brightness? brightness,
  ColorScheme? dynamicScheme,
}) {
  final resolvedBrightness =
      brightness ?? (settings.mode == KuiMode.dark ? Brightness.dark : Brightness.light);
  final definition = KuiThemeDefinitions.of(settings.theme);
  if (settings.accentMode == KuiAccentMode.materialYou && dynamicScheme != null) {
    return settings.highContrast ? _highContrast(dynamicScheme) : dynamicScheme;
  }
  return definition.scheme(settings.accentMode, settings.accent, resolvedBrightness);
}

ColorScheme _highContrast(ColorScheme scheme) {
  final dark = scheme.brightness == Brightness.dark;
  final surface = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  final onSurface = dark ? Colors.white : Colors.black;
  return scheme.copyWith(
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

/// Construye el [ThemeData] completo a partir de los ajustes y el esquema
/// dinámico (Material You) opcional.
ThemeData kuiSettingsThemeData(
  KuiSettings settings, {
  Brightness? brightness,
  ColorScheme? dynamicScheme,
  String? fontFamily,
}) {
  final resolvedBrightness =
      brightness ?? (settings.mode == KuiMode.dark ? Brightness.dark : Brightness.light);
  final definition = KuiThemeDefinitions.of(settings.theme);
  final scheme = kuiResolveColorScheme(
    settings,
    brightness: resolvedBrightness,
    dynamicScheme: dynamicScheme,
  );
  return kuiThemeData(
    style: settings.theme,
    dark: resolvedBrightness == Brightness.dark,
    colorScheme: scheme,
    fontFamily: fontFamily ?? definition.fontFamily,
    highContrast: settings.highContrast,
  );
}

/// Escala de texto aplicada a [MediaQuery] según los ajustes.
TextScaler kuiTextScaler(KuiSettings settings) =>
    TextScaler.linear(settings.textScale.multiplier);

/// Inherited widget con el controlador y el perfil de la app.
class KuiSettingsScope extends InheritedWidget {
  const KuiSettingsScope({
    super.key,
    required this.controller,
    required this.child,
  }) : super(child: child);

  final KuiSettingsController controller;

  final Widget child;

  static KuiSettingsController controllerOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KuiSettingsScope>();
    if (scope == null) {
      throw FlutterError(
        'KuiSettingsScope no está en el árbol. Envuelve la app con KuiSettingsScope.',
      );
    }
    return scope.controller;
  }

  static KuiSettingsProfile profileOf(BuildContext context) =>
      controllerOf(context).profile;

  @override
  bool updateShouldNotify(KuiSettingsScope oldWidget) =>
      controller != oldWidget.controller;
}

/// Aplica accesibilidad (escala de texto y movimiento) sin duplicar
/// [MediaQuery] en cada pantalla.
class KuiSettingsAccessibility extends StatelessWidget {
  const KuiSettingsAccessibility({
    super.key,
    required this.settings,
    required this.child,
  });

  final KuiSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = MediaQuery.maybeOf(context);
    if (base == null) return child;
    return MediaQuery(
      data: base.copyWith(
        textScaler: kuiTextScaler(settings),
        disableAnimations: settings.reduceMotion,
      ),
      child: child,
    );
  }
}