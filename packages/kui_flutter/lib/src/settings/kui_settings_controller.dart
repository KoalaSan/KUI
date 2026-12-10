import 'dart:convert';

import 'package:flutter/material.dart';

import 'kui_settings_models.dart';
import 'kui_settings_profile.dart';
import 'kui_settings_store.dart';

/// Estado y persistencia de los ajustes. Es un [ChangeNotifier], por lo que
/// cualquier widget puede escuchar cambios y reaccionar al tema/idioma.
class KuiSettingsController extends ChangeNotifier {
  KuiSettingsController({
    required KuiSettingsProfile profile,
    KuiSettings? initial,
    KuiSettingsStore? store,
  })  : _profile = profile,
        _settings = (initial ?? const KuiSettings()).sanitized(),
        _store = store;

  final KuiSettingsProfile _profile;
  final KuiSettingsStore? _store;
  KuiSettings _settings;
  final List<KuiSettings> _undoStack = <KuiSettings>[];
  final List<KuiSettings> _redoStack = <KuiSettings>[];
  Future<void>? _saveFuture;
  Object? lastSaveError;

  KuiSettingsProfile get profile => _profile;
  KuiSettings get settings => _settings;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  /// Carga la última versión persistida. Si no hay datos, usa los valores
  /// por defecto de [initial] (o `KuiSettings`).
  Future<void> load() async {
    final stored = await _store?.load();
    if (stored != null) _settings = stored.sanitized();
    notifyListeners();
  }

  /// Aplica una opción por su ID. Devuelve false si la opción no existe o está
  /// deshabilitada para la app. El cambio se persiste en segundo plano; usa
  /// [flush] si necesitas esperar a la escritura.
  bool setSetting(String id, Object? value) {
    final option = _optionById(id);
    if (option == null || !_profile.isOptionEnabled(option)) return false;
    final next = _applyOption(_settings, id, value);
    if (next == null) return false;
    _commit(next);
    return true;
  }

  /// Reemplaza todos los ajustes. Usado por restauración de copias.
  void replaceSettings(KuiSettings settings) {
    _commit(settings, pushUndo: true);
  }

  /// Deshace el último cambio. Devuelve false si no hay historial.
  bool undo() {
    if (_undoStack.isEmpty) return false;
    final previous = _undoStack.removeLast();
    _redoStack.add(_settings);
    _applyStored(previous);
    return true;
  }

  /// Rehaz el último cambio deshecho.
  bool redo() {
    if (_redoStack.isEmpty) return false;
    final next = _redoStack.removeLast();
    _undoStack.add(_settings);
    _applyStored(next);
    return true;
  }

  /// Restablece una categoría o todas las preferencias. Se conservan los
  /// valores específicos de la app ([KuiSettings.values]).
  void reset({String? categoryId}) {
    final next = categoryId == null ? _resetAll(_settings) : _resetCategory(_settings, categoryId);
    _commit(next);
  }

  /// Exporta una copia legible de los ajustes, con metadatos de formato.
  String exportBackup() => _settings.toBackupJson();

  /// Importa y aplica una copia. No muta el estado si la copia es inválida.
  KuiImportResult importBackup(String source) {
    try {
      final imported = KuiSettings.fromBackupJson(source);
      _commit(imported);
      return KuiImportResult(applied: true, settings: _settings);
    } catch (error) {
      return KuiImportResult(
        applied: false,
        error: error is KuiSettingsFormatException ? error.message : '$error',
      );
    }
  }

  /// Alias explícito para pantallas de restauración.
  KuiImportResult restoreBackup(String source) => importBackup(source);

  /// Espera a la escritura pendiente (útil antes de cerrar la app).
  Future<void> flush() => _saveFuture ?? Future<void>.value();

  void setAccent(
    KuiAccentMode mode,
    Color? color,
    List<Color> favorites,
    List<Color> recent,
  ) {
    _commit(
      _settings.copyWith(
        accentMode: mode,
        accent: mode == KuiAccentMode.manual ? color : null,
        clearAccent: mode != KuiAccentMode.manual,
        favoriteAccents: favorites,
        recentAccents: recent,
      ),
    );
  }

  KuiSettingsOption? _optionById(String id) {
    for (final category in _profile.categories) {
      for (final option in category.options) {
        if (option.id == id) return option;
      }
    }
    return null;
  }

  KuiSettings? _applyOption(KuiSettings current, String id, Object? incoming) {
    if (incoming == null) return null;
    switch (id) {
      case 'appearance.theme':
        return current.copyWith(theme: _enumValue(incoming, KuiStyle.values, current.theme));
      case 'appearance.mode':
        return current.copyWith(mode: _enumValue(incoming, KuiMode.values, current.mode));
      case 'appearance.accentMode':
        return current.copyWith(
          accentMode: _enumValue(incoming, KuiAccentMode.values, current.accentMode),
        );
      case 'appearance.accent':
        final color = incoming is Color ? incoming : kuiParseHex(incoming.toString());
        if (color == null) return null;
        return current.copyWith(accent: color, accentMode: KuiAccentMode.manual);
      case 'icons.shape':
        return current.copyWith(iconShape: _enumValue(incoming, KuiIconShape.values, current.iconShape));
      case 'icons.tint':
        return current.copyWith(iconTint: _enumValue(incoming, KuiIconTint.values, current.iconTint));
      case 'language.locale':
        return current.copyWith(locale: incoming.toString());
      case 'accessibility.textScale':
        return current.copyWith(
          textScale: _enumValue(incoming, KuiTextScale.values, current.textScale),
        );
      case 'accessibility.reduceMotion':
        return current.copyWith(reduceMotion: incoming is bool ? incoming : false);
      case 'accessibility.highContrast':
        return current.copyWith(highContrast: incoming is bool ? incoming : false);
      case 'notifications.enabled':
        return current.copyWith(notificationsEnabled: incoming is bool ? incoming : current.notificationsEnabled);
      case 'notifications.sound':
        return current.copyWith(notificationSound: incoming is bool ? incoming : current.notificationSound);
      case 'notifications.vibration':
        return current.copyWith(
          notificationVibration: incoming is bool ? incoming : current.notificationVibration,
        );
      case 'notifications.quietHours':
        return current.copyWith(quietHours: incoming is bool ? incoming : current.quietHours);
      case 'notifications.quietStart':
        return current.copyWith(quietStart: incoming.toString());
      case 'notifications.quietEnd':
        return current.copyWith(quietEnd: incoming.toString());
      case 'privacy.appLock':
        return current.copyWith(appLockEnabled: incoming is bool ? incoming : current.appLockEnabled);
      case 'privacy.biometric':
        return current.copyWith(biometricUnlock: incoming is bool ? incoming : current.biometricUnlock);
      case 'privacy.autoLock':
        return current.copyWith(autoLockMinutes: _intValue(incoming, current.autoLockMinutes));
      case 'privacy.hideContent':
        return current.copyWith(
          hideContentWhenLocked: incoming is bool ? incoming : current.hideContentWhenLocked,
        );
      case 'privacy.analytics':
        return current.copyWith(analyticsEnabled: incoming is bool ? incoming : current.analyticsEnabled);
      case 'privacy.crashReporting':
        return current.copyWith(
          crashReportingEnabled: incoming is bool ? incoming : current.crashReportingEnabled,
        );
      case 'privacy.shareUsage':
        return current.copyWith(shareUsageData: incoming is bool ? incoming : current.shareUsageData);
      case 'storage.autoOffline':
        return current.copyWith(autoOffline: incoming is bool ? incoming : current.autoOffline);
      case 'storage.cacheLimitMb':
        return current.copyWith(cacheLimitMb: _intValue(incoming, current.cacheLimitMb));
      case 'storage.offlineLimitMb':
        return current.copyWith(offlineLimitMb: _intValue(incoming, current.offlineLimitMb));
      default:
        final normalized = _normalizeValue(incoming);
        if (normalized == null) return null;
        return current.withValue(id, normalized);
    }
  }

  KuiSettings _resetAll(KuiSettings current) {
    return KuiSettings(values: current.values);
  }

  KuiSettings _resetCategory(KuiSettings current, String categoryId) {
    switch (categoryId) {
      case 'appearance':
        return current.copyWith(
          theme: KuiStyle.minimal,
          mode: KuiMode.system,
          accentMode: KuiAccentMode.theme,
          clearAccent: true,
        );
      case 'icons':
        return current.copyWith(
          iconShape: KuiIconShape.adaptive,
          iconTint: KuiIconTint.theme,
        );
      case 'language':
        return current.copyWith(clearLocale: true);
      case 'accessibility':
        return current.copyWith(
          textScale: KuiTextScale.standard,
          reduceMotion: false,
          highContrast: false,
        );
      case 'notifications':
        return current.copyWith(
          notificationsEnabled: true,
          notificationSound: true,
          notificationVibration: true,
          quietHours: false,
          quietStart: '23:00',
          quietEnd: '07:00',
        );
      case 'privacy':
        return current.copyWith(
          appLockEnabled: false,
          biometricUnlock: false,
          autoLockMinutes: 5,
          hideContentWhenLocked: true,
          analyticsEnabled: false,
          crashReportingEnabled: false,
          shareUsageData: false,
        );
      case 'storage':
        return current.copyWith(
          autoOffline: false,
          cacheLimitMb: 256,
          offlineLimitMb: 1024,
        );
      default:
        return current;
    }
  }

  void _commit(KuiSettings next, {bool pushUndo = true}) {
    final sanitized = next.sanitized();
    if (jsonEncode(sanitized.toJson()) == jsonEncode(_settings.toJson())) return;
    if (pushUndo) {
      _undoStack.add(_settings);
      if (_undoStack.length > 30) _undoStack.removeAt(0);
      _redoStack.clear();
    }
    _settings = sanitized;
    notifyListeners();
    _scheduleSave();
  }

  void _applyStored(KuiSettings settings) {
    _settings = settings.sanitized();
    notifyListeners();
    _scheduleSave();
  }

  void _scheduleSave() {
    final store = _store;
    if (store == null) return;
    final settings = _settings;
    _saveFuture = store.save(settings).then<void>(
      (_) {
        lastSaveError = null;
      },
      onError: (Object error) {
        lastSaveError = error;
      },
    );
  }

  static T _enumValue<T extends Enum>(Object? value, List<T> values, T fallback) =>
      _enum(value, values, fallback);

  static T _enum<T extends Enum>(Object? value, List<T> values, T fallback) {
    if (value is String) {
      for (final candidate in values) {
        if (candidate.name == value) return candidate;
      }
    }
    return fallback;
  }

  static int _intValue(Object? value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static Object? _normalizeValue(Object? value) {
    if (value == null || value is bool || value is num || value is String) return value;
    if (value is Color) return kuiColorToHex(value);
    if (value is List) return value.map(_normalizeValue).toList();
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries) entry.key.toString(): _normalizeValue(entry.value),
      };
    }
    return value.toString();
  }
}