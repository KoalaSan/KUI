import 'dart:convert';

import 'package:flutter/material.dart';

import '../kui_theme.dart';
export '../kui_theme.dart';

/// Versión del esquema de preferencias. Cambiarla exige una migración.
const int kuiSettingsSchemaVersion = 1;

/// Forma del icono de aplicación o de widget.
enum KuiIconShape { adaptive, circle, squircle, rounded, square }

extension KuiIconShapeLabel on KuiIconShape {
  String get label => switch (this) {
        KuiIconShape.adaptive => 'Adaptativo',
        KuiIconShape.circle => 'Círculo',
        KuiIconShape.squircle => 'Squircle',
        KuiIconShape.rounded => 'Esquina redondeada',
        KuiIconShape.square => 'Cuadrado',
      };
}

/// Tinte aplicable al icono.
enum KuiIconTint { theme, primary, monochrome }

extension KuiIconTintLabel on KuiIconTint {
  String get label => switch (this) {
        KuiIconTint.theme => 'Tema',
        KuiIconTint.primary => 'Acento',
        KuiIconTint.monochrome => 'Monocromático',
      };
}

/// Escala de texto. Los multiplicadores son orientativos y respetan el texto
/// base del sistema; la app puede combinarlos con su escala preferida.
enum KuiTextScale { compact, small, standard, large, larger, extraLarge }

extension KuiTextScaleLabel on KuiTextScale {
  String get label => switch (this) {
        KuiTextScale.compact => 'Compacta',
        KuiTextScale.small => 'Pequeña',
        KuiTextScale.standard => 'Estándar',
        KuiTextScale.large => 'Grande',
        KuiTextScale.larger => 'Extra grande',
        KuiTextScale.extraLarge => 'Muy grande',
      };

  double get multiplier => switch (this) {
        KuiTextScale.compact => 0.85,
        KuiTextScale.small => 0.92,
        KuiTextScale.standard => 1.0,
        KuiTextScale.large => 1.15,
        KuiTextScale.larger => 1.3,
        KuiTextScale.extraLarge => 1.5,
      };
}

/// Tipos de opción soportados por los componentes genéricos de ajustes.
enum KuiSettingKind { toggle, choice, text, number, time, color }

/// Una opción genérica de ajustes. Los componentes reutilizan este modelo para
/// categorías comunes y específicas de cada aplicación.
@immutable
class KuiSettingsOption {
  const KuiSettingsOption({
    required this.id,
    required this.title,
    required this.kind,
    this.subtitle,
    this.choices = const <KuiChoice>[],
    this.defaultValue,
    this.helpText,
    this.enabled = true,
    this.order = 0,
    this.valueBuilder,
  });

  final String id;
  final String title;
  final KuiSettingKind kind;
  final String? subtitle;
  final List<KuiChoice> choices;
  final Object? defaultValue;
  final String? helpText;
  final bool enabled;
  final int order;
  final String Function(KuiSettings settings)? valueBuilder;
}

@immutable
class KuiChoice {
  const KuiChoice({
    required this.value,
    required this.label,
    this.icon,
    this.subtitle,
  });

  final String value;
  final String label;
  final IconData? icon;
  final String? subtitle;
}

/// Acción con efecto (limpiar caché, exportar, comprobar actualizaciones, etc.).
@immutable
class KuiSettingsAction {
  const KuiSettingsAction({
    required this.id,
    required this.title,
    this.subtitle,
    this.icon,
    this.destructive = false,
    required this.onAction,
  });

  final String id;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool destructive;
  final Future<void> Function() onAction;
}

@immutable
class KuiSettingsCategory {
  const KuiSettingsCategory({
    required this.id,
    required this.title,
    this.subtitle,
    this.icon,
    this.options = const <KuiSettingsOption>[],
    this.actions = const <KuiSettingsAction>[],
  });

  final String id;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<KuiSettingsOption> options;
  final List<KuiSettingsAction> actions;

  factory KuiSettingsCategory.custom(
    String id,
    String title, {
    String? subtitle,
    IconData? icon,
    List<KuiSettingsOption> options = const <KuiSettingsOption>[],
    List<KuiSettingsAction> actions = const <KuiSettingsAction>[],
  }) {
    return KuiSettingsCategory(
      id: id,
      title: title,
      subtitle: subtitle,
      icon: icon ?? Icons.tune,
      options: options,
      actions: actions,
    );
  }
}

class KuiSettingsFormatException implements Exception {
  const KuiSettingsFormatException(this.message);

  final String message;

  @override
  String toString() => 'KuiSettingsFormatException: $message';
}

/// Resultado de importar o restaurar una copia.
@immutable
class KuiImportResult {
  const KuiImportResult({
    required this.applied,
    this.settings,
    this.warnings = const <String>[],
    this.error,
  });

  final bool applied;
  final KuiSettings? settings;
  final List<String> warnings;
  final String? error;

  bool get ok => applied && error == null;
}

/// Ajustes universales y extensibles de una app K.
///
/// Los campos comunes tienen tipos tipados. Los valores adicionales se guardan
/// en [values] con claves de prefijo de app (`notifications.reminders`, etc.),
/// así las apps no necesitan forkear el esquema.
@immutable
class KuiSettings {
  const KuiSettings({
    this.schemaVersion = kuiSettingsSchemaVersion,
    this.theme = KuiStyle.minimal,
    this.mode = KuiMode.system,
    this.accentMode = KuiAccentMode.theme,
    this.accent,
    this.favoriteAccents = const <Color>[],
    this.recentAccents = const <Color>[],
    this.iconShape = KuiIconShape.adaptive,
    this.iconTint = KuiIconTint.theme,
    this.locale,
    this.textScale = KuiTextScale.standard,
    this.reduceMotion = false,
    this.highContrast = false,
    this.notificationsEnabled = true,
    this.notificationSound = true,
    this.notificationVibration = true,
    this.quietHours = false,
    this.quietStart = '23:00',
    this.quietEnd = '07:00',
    this.appLockEnabled = false,
    this.biometricUnlock = false,
    this.autoLockMinutes = 5,
    this.hideContentWhenLocked = true,
    this.analyticsEnabled = false,
    this.crashReportingEnabled = false,
    this.shareUsageData = false,
    this.autoOffline = false,
    this.cacheLimitMb = 256,
    this.offlineLimitMb = 1024,
    this.values = const <String, Object?>{},
  });

  final int schemaVersion;
  final KuiStyle theme;
  final KuiMode mode;
  final KuiAccentMode accentMode;
  final Color? accent;
  final List<Color> favoriteAccents;
  final List<Color> recentAccents;
  final KuiIconShape iconShape;
  final KuiIconTint iconTint;
  final String? locale;
  final KuiTextScale textScale;
  final bool reduceMotion;
  final bool highContrast;
  final bool notificationsEnabled;
  final bool notificationSound;
  final bool notificationVibration;
  final bool quietHours;
  final String quietStart;
  final String quietEnd;
  final bool appLockEnabled;
  final bool biometricUnlock;
  final int autoLockMinutes;
  final bool hideContentWhenLocked;
  final bool analyticsEnabled;
  final bool crashReportingEnabled;
  final bool shareUsageData;
  final bool autoOffline;
  final int cacheLimitMb;
  final int offlineLimitMb;
  final Map<String, Object?> values;

  KuiSettings copyWith({
    KuiStyle? theme,
    KuiMode? mode,
    KuiAccentMode? accentMode,
    Color? accent,
    bool clearAccent = false,
    List<Color>? favoriteAccents,
    List<Color>? recentAccents,
    KuiIconShape? iconShape,
    KuiIconTint? iconTint,
    String? locale,
    bool clearLocale = false,
    KuiTextScale? textScale,
    bool? reduceMotion,
    bool? highContrast,
    bool? notificationsEnabled,
    bool? notificationSound,
    bool? notificationVibration,
    bool? quietHours,
    String? quietStart,
    String? quietEnd,
    bool? appLockEnabled,
    bool? biometricUnlock,
    int? autoLockMinutes,
    bool? hideContentWhenLocked,
    bool? analyticsEnabled,
    bool? crashReportingEnabled,
    bool? shareUsageData,
    bool? autoOffline,
    int? cacheLimitMb,
    int? offlineLimitMb,
    Map<String, Object?>? values,
    bool clearValues = false,
  }) {
    return KuiSettings(
      schemaVersion: schemaVersion,
      theme: theme ?? this.theme,
      mode: mode ?? this.mode,
      accentMode: accentMode ?? this.accentMode,
      accent: clearAccent ? null : (accent ?? this.accent),
      favoriteAccents: favoriteAccents ?? this.favoriteAccents,
      recentAccents: recentAccents ?? this.recentAccents,
      iconShape: iconShape ?? this.iconShape,
      iconTint: iconTint ?? this.iconTint,
      locale: clearLocale ? null : (locale ?? this.locale),
      textScale: textScale ?? this.textScale,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      highContrast: highContrast ?? this.highContrast,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationSound: notificationSound ?? this.notificationSound,
      notificationVibration: notificationVibration ?? this.notificationVibration,
      quietHours: quietHours ?? this.quietHours,
      quietStart: quietStart ?? this.quietStart,
      quietEnd: quietEnd ?? this.quietEnd,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricUnlock: biometricUnlock ?? this.biometricUnlock,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      hideContentWhenLocked: hideContentWhenLocked ?? this.hideContentWhenLocked,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportingEnabled: crashReportingEnabled ?? this.crashReportingEnabled,
      shareUsageData: shareUsageData ?? this.shareUsageData,
      autoOffline: autoOffline ?? this.autoOffline,
      cacheLimitMb: cacheLimitMb ?? this.cacheLimitMb,
      offlineLimitMb: offlineLimitMb ?? this.offlineLimitMb,
      values: clearValues ? const <String, Object?>{} : (values ?? this.values),
    );
  }

  KuiSettings withValue(String key, Object? value) {
    return copyWith(values: <String, Object?>{...values, key: value});
  }

  T? value<T>(String key, {T? fallback}) {
    final value = values[key];
    return value is T ? value : fallback;
  }

  bool hasValue(String key) => values.containsKey(key);

  KuiSettings withoutValue(String key) {
    final next = Map<String, Object?>.of(values)..remove(key);
    return copyWith(values: next);
  }

  Color? get effectiveAccent {
    if (accentMode == KuiAccentMode.manual) return accent;
    return null;
  }

  KuiSettings sanitized() {
    final nextCache = cacheLimitMb <= 0 ? 256 : cacheLimitMb;
    final nextOffline = offlineLimitMb <= 0 ? 1024 : offlineLimitMb;
    final nextAutoLock = autoLockMinutes <= 0 ? 5 : autoLockMinutes;
    final nextFavorites = _normalizeColors(favoriteAccents);
    final nextRecent = _normalizeColors(recentAccents);
    final nextStart = _isValidTime(quietStart) ? quietStart : '23:00';
    final nextEnd = _isValidTime(quietEnd) ? quietEnd : '07:00';
    if (nextCache == cacheLimitMb &&
        nextOffline == offlineLimitMb &&
        nextAutoLock == autoLockMinutes &&
        listEquals(nextFavorites, favoriteAccents) &&
        listEquals(nextRecent, recentAccents) &&
        nextStart == quietStart &&
        nextEnd == quietEnd) {
      return this;
    }
    return copyWith(
      cacheLimitMb: nextCache,
      offlineLimitMb: nextOffline,
      autoLockMinutes: nextAutoLock,
      favoriteAccents: nextFavorites,
      recentAccents: nextRecent,
      quietStart: nextStart,
      quietEnd: nextEnd,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'schemaVersion': schemaVersion,
      'theme': theme.name,
      'mode': mode.name,
      'accentMode': accentMode.name,
      'accent': accent == null ? null : kuiColorToHex(accent!),
      'favoriteAccents': favoriteAccents.map(kuiColorToHex).toList(),
      'recentAccents': recentAccents.map(kuiColorToHex).toList(),
      'iconShape': iconShape.name,
      'iconTint': iconTint.name,
      'locale': locale,
      'textScale': textScale.name,
      'reduceMotion': reduceMotion,
      'highContrast': highContrast,
      'notificationsEnabled': notificationsEnabled,
      'notificationSound': notificationSound,
      'notificationVibration': notificationVibration,
      'quietHours': quietHours,
      'quietStart': quietStart,
      'quietEnd': quietEnd,
      'appLockEnabled': appLockEnabled,
      'biometricUnlock': biometricUnlock,
      'autoLockMinutes': autoLockMinutes,
      'hideContentWhenLocked': hideContentWhenLocked,
      'analyticsEnabled': analyticsEnabled,
      'crashReportingEnabled': crashReportingEnabled,
      'shareUsageData': shareUsageData,
      'autoOffline': autoOffline,
      'cacheLimitMb': cacheLimitMb,
      'offlineLimitMb': offlineLimitMb,
      'values': _decodeValues(values),
    };
  }

  static KuiSettings fromJson(Map<String, Object?> json) {
    final schema = json['schemaVersion'] is num
        ? (json['schemaVersion'] as num).toInt()
        : 1;
    if (schema > kuiSettingsSchemaVersion) {
      throw KuiSettingsFormatException(
        'Esquema de preferencias futuro ($schema). Actualiza la app para leerlo.',
      );
    }
    final migrated = _migrate(json, schema);
    final accent = _readColor(migrated['accent']);
    final accentMode = _readEnum(
      migrated['accentMode'],
      KuiAccentMode.values,
      KuiAccentMode.theme,
    );
    final resolvedAccentMode = accent == null && accentMode == KuiAccentMode.manual
        ? KuiAccentMode.theme
        : accentMode;
    return KuiSettings(
      schemaVersion: kuiSettingsSchemaVersion,
      theme: _readEnum(migrated['theme'], KuiStyle.values, KuiStyle.minimal),
      mode: _readEnum(migrated['mode'], KuiMode.values, KuiMode.system),
      accentMode: resolvedAccentMode,
      accent: accent,
      favoriteAccents: _readColors(migrated['favoriteAccents']),
      recentAccents: _readColors(migrated['recentAccents']),
      iconShape: _readEnum(migrated['iconShape'], KuiIconShape.values, KuiIconShape.adaptive),
      iconTint: _readEnum(migrated['iconTint'], KuiIconTint.values, KuiIconTint.theme),
      locale: migrated['locale'] is String ? migrated['locale'] as String : null,
      textScale: _readEnum(migrated['textScale'], KuiTextScale.values, KuiTextScale.standard),
      reduceMotion: _readBool(migrated['reduceMotion'], false),
      highContrast: _readBool(migrated['highContrast'], false),
      notificationsEnabled: _readBool(migrated['notificationsEnabled'], true),
      notificationSound: _readBool(migrated['notificationSound'], true),
      notificationVibration: _readBool(migrated['notificationVibration'], true),
      quietHours: _readBool(migrated['quietHours'], false),
      quietStart: _readTime(migrated['quietStart'], '23:00'),
      quietEnd: _readTime(migrated['quietEnd'], '07:00'),
      appLockEnabled: _readBool(migrated['appLockEnabled'], false),
      biometricUnlock: _readBool(migrated['biometricUnlock'], false),
      autoLockMinutes: _readInt(migrated['autoLockMinutes'], 5),
      hideContentWhenLocked: _readBool(migrated['hideContentWhenLocked'], true),
      analyticsEnabled: _readBool(migrated['analyticsEnabled'], false),
      crashReportingEnabled: _readBool(migrated['crashReportingEnabled'], false),
      shareUsageData: _readBool(migrated['shareUsageData'], false),
      autoOffline: _readBool(migrated['autoOffline'], false),
      cacheLimitMb: _readInt(migrated['cacheLimitMb'], 256),
      offlineLimitMb: _readInt(migrated['offlineLimitMb'], 1024),
      values: _readValues(migrated['values']),
    ).sanitized();
  }

  String toBackupJson() {
    return jsonEncode(<String, Object?>{
      'format': 'kui-settings-backup',
      'formatVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': toJson(),
    });
  }

  static KuiSettings fromBackupJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) {
      throw const KuiSettingsFormatException('La copia no es un objeto JSON válido.');
    }
    final raw = decoded['settings'];
    if (raw is! Map<String, Object?>) {
      throw const KuiSettingsFormatException('Falta el objeto "settings" en la copia.');
    }
    return fromJson(raw);
  }
}

List<Color> _normalizeColors(List<Color> colors) {
  final seen = <Color>{};
  final result = <Color>[];
  for (final color in colors) {
    if (seen.add(color)) result.add(color);
  }
  return result;
}

bool listEquals(List<Color> a, List<Color> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _isValidTime(String value) {
  final match = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').firstMatch(value);
  return match != null;
}

Color? _readColor(Object? value) {
  if (value is! String) return null;
  final cleaned = value.trim().replaceFirst('#', '').toUpperCase();
  if (cleaned.length == 6) {
    if (!RegExp(r'^[0-9A-F]{6}$').hasMatch(cleaned)) return null;
    return Color(int.parse('FF$cleaned', radix: 16));
  }
  if (cleaned.length == 8) {
    if (!RegExp(r'^[0-9A-F]{8}$').hasMatch(cleaned)) return null;
    return Color(int.parse(cleaned, radix: 16));
  }
  return null;
}

List<Color> _readColors(Object? value) {
  if (value is! List) return const <Color>[];
  final result = <Color>[];
  for (final item in value) {
    final color = _readColor(item);
    if (color != null) result.add(color);
  }
  return result;
}

Map<String, Object?> _readValues(Object? value) {
  if (value is! Map) return const <String, Object?>{};
  final result = <String, Object?>{};
  value.forEach((key, dynamic value) {
    if (key is String) result[key] = _safeJson(value);
  });
  return result;
}

Object? _safeJson(Object? value) {
  if (value == null || value is bool || value is num || value is String) return value;
  if (value is Color) return kuiColorToHex(value);
  if (value is List) return value.map(_safeJson).toList();
  if (value is Map) {
    return <String, Object?>{
      for (final entry in value.entries)
        if (entry.key is String) entry.key.toString(): _safeJson(entry.value),
    };
  }
  return value.toString();
}

Map<String, Object?> _decodeValues(Map<String, Object?> values) {
  return <String, Object?>{
    for (final entry in values.entries) entry.key: _safeJson(entry.value),
  };
}

T _readEnum<T extends Enum>(Object? value, List<T> values, T fallback) {
  if (value is String) {
    for (final candidate in values) {
      if (candidate.name == value) return candidate;
    }
  }
  return fallback;
}

bool _readBool(Object? value, bool fallback) => value is bool ? value : fallback;

int _readInt(Object? value, int fallback) =>
    value is int ? value : fallback;

String _readTime(Object? value, String fallback) {
  if (value is String && _isValidTime(value)) return value;
  return fallback;
}

Map<String, Object?> _migrate(Map<String, Object?> json, int schema) {
  var current = json;
  while (current['schemaVersion'] is num &&
      (current['schemaVersion'] as num).toInt() < kuiSettingsSchemaVersion) {
    final version = (current['schemaVersion'] as num).toInt();
    final next = _migrations[version]?.call(current);
    if (next == null) break;
    current = next;
  }
  return current;
}

const Map<int, Map<String, Object?> Function(Map<String, Object?>)> _migrations = {
  0: _migrateV0,
};

Map<String, Object?> _migrateV0(Map<String, Object?> json) {
  final accent = _readColor(json['accentHex'] ?? json['accent']);
  final useMaterialYou = json['useMaterialYou'] == true;
  final accentMode = accent != null
      ? KuiAccentMode.manual
      : (useMaterialYou ? KuiAccentMode.materialYou : KuiAccentMode.theme);
  return <String, Object?>{
    'schemaVersion': kuiSettingsSchemaVersion,
    'theme': json['theme'] ?? 'minimal',
    'mode': json['mode'] ?? 'system',
    'accentMode': accentMode.name,
    'accent': accent == null ? null : kuiColorToHex(accent),
    'favoriteAccents': json['favoriteAccents'] ?? const <Object?>[],
    'recentAccents': json['recentAccents'] ?? const <Object?>[],
    'iconShape': json['iconShape'] ?? 'adaptive',
    'iconTint': json['iconTint'] ?? 'theme',
    'locale': json['locale'],
    'textScale': json['textScale'] ?? 'standard',
    'reduceMotion': json['reduceMotion'] ?? false,
    'highContrast': json['highContrast'] ?? false,
    'notificationsEnabled': json['notificationsEnabled'] ?? true,
    'notificationSound': json['notificationSound'] ?? true,
    'notificationVibration': json['notificationVibration'] ?? true,
    'quietHours': json['quietHours'] ?? false,
    'quietStart': json['quietStart'] ?? '23:00',
    'quietEnd': json['quietEnd'] ?? '07:00',
    'appLockEnabled': json['appLockEnabled'] ?? false,
    'biometricUnlock': json['biometricUnlock'] ?? false,
    'autoLockMinutes': json['autoLockMinutes'] ?? 5,
    'hideContentWhenLocked': json['hideContentWhenLocked'] ?? true,
    'analyticsEnabled': json['analyticsEnabled'] ?? false,
    'crashReportingEnabled': json['crashReportingEnabled'] ?? false,
    'shareUsageData': json['shareUsageData'] ?? false,
    'autoOffline': json['autoOffline'] ?? false,
    'cacheLimitMb': json['cacheLimitMb'] ?? 256,
    'offlineLimitMb': json['offlineLimitMb'] ?? 1024,
  };
}

String kuiColorToHex(Color color) {
  String channel(double value) => (value * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${channel(color.r)}${channel(color.g)}${channel(color.b)}'
      '${color.a == 1 ? '' : channel(color.a)}';
}

Color? kuiParseHex(String? value) {
  if (value == null) return null;
  return _readColor(value);
}