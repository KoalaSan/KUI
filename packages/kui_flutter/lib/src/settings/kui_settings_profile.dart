import 'package:flutter/material.dart';

import 'kui_settings_catalog.dart';
import 'kui_settings_models.dart';

/// Idioma disponible en una app. `code == null` representa "Sistema".
@immutable
class KuiLanguage {
  const KuiLanguage(this.code, this.name, {this.nativeName});

  final String? code;
  final String name;
  final String? nativeName;

  String get label => nativeName ?? name;
}

@immutable
class KuiLicense {
  const KuiLicense({required this.name, this.url, this.text});

  final String name;
  final String? url;
  final String? text;
}

@immutable
class KuiHelpEntry {
  const KuiHelpEntry({required this.title, this.body, this.url});

  final String title;
  final String? body;
  final String? url;
}

@immutable
class KuiUpdateCheck {
  const KuiUpdateCheck({
    required this.upToDate,
    this.latestVersion,
    this.releaseUrl,
    this.notes,
    this.error,
  });

  final bool upToDate;
  final String? latestVersion;
  final String? releaseUrl;
  final String? notes;
  final String? error;

  bool get hasUpdate => !upToDate && error == null;
}

abstract class KuiUpdateChecker {
  const KuiUpdateChecker();

  /// Consulta la última versión publicada. La app implementa su fuente.
  Future<KuiUpdateCheck> check();
}

@immutable
class KuiStorageInfo {
  const KuiStorageInfo({
    required this.usedBytes,
    required this.limitBytes,
    this.cacheBytes = 0,
  });

  final int usedBytes;
  final int limitBytes;
  final int cacheBytes;

  int get freeBytes => (limitBytes - usedBytes).clamp(0, limitBytes);

  double get usedFraction {
    if (limitBytes <= 0) return 0;
    return (usedBytes / limitBytes).clamp(0.0, 1.0);
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(value >= 10 || unit == 0 ? 0 : 1)} ${units[unit]}';
  }
}

/// Configuración por aplicación de la plataforma de ajustes.
///
/// Por defecto todas las categorías y opciones comunes están habilitadas. Una
/// app lista solo las que necesita con [enabledCategoryIds]/[enabledOptionIds]
/// (si están vacías se usa la lista negra) o deshabilita categorías/opciones
/// concretas. Las categorías personalizadas se añaden con
/// [KuiSettingsCategory.custom] y usan los mismos componentes genéricos.
class KuiSettingsProfile {
  KuiSettingsProfile({
    required this.appId,
    this.appName = 'KUI',
    this.version = '0.0.0',
    this.buildNumber,
    this.packageName,
    this.kuiVersion = '0.3.0',
    this.enabledCategoryIds = const <String>{},
    this.disabledCategoryIds = const <String>{},
    this.enabledOptionIds = const <String>{},
    this.disabledOptionIds = const <String>{},
    this.customCategories = const <KuiSettingsCategory>[],
    this.languages = const <KuiLanguage>[
      KuiLanguage('es', 'Español'),
      KuiLanguage('en', 'English'),
    ],
    this.licenses = const <KuiLicense>[
      KuiLicense(
        name: 'KUI',
        url: 'https://github.com/KoalaSan/KUI/blob/main/LICENSE',
        text: 'Licencia Apache-2.0. Los tokens, documentación y recursos '
            'originales de este repositorio se distribuyen bajo Apache-2.0.',
      ),
    ],
    this.helpEntries = const <KuiHelpEntry>[],
    this.updateChecker,
    this.storageInfo,
    this.onClearCache,
    this.onExportAppData,
    this.onRestoreAppData,
    this.privacyPolicyUrl,
    this.termsUrl,
    this.supportUrl,
    this.websiteUrl,
  });

  final String appId;
  final String appName;
  final String version;
  final String? buildNumber;
  final String? packageName;
  final String kuiVersion;

  /// Si no está vacío, solo estas categorías se muestran. Las categorías
  /// personalizadas deben incluirse aquí también.
  final Set<String> enabledCategoryIds;
  final Set<String> disabledCategoryIds;

  /// Si no está vacío, solo estas opciones se muestran. Los IDs pueden ser
  /// comunes (`appearance.theme`) o de una categoría personalizada.
  final Set<String> enabledOptionIds;
  final Set<String> disabledOptionIds;

  final List<KuiSettingsCategory> customCategories;
  final List<KuiLanguage> languages;
  final List<KuiLicense> licenses;
  final List<KuiHelpEntry> helpEntries;
  final KuiUpdateChecker? updateChecker;
  final KuiStorageInfo? storageInfo;
  final Future<void> Function()? onClearCache;
  final Future<String?> Function()? onExportAppData;
  final Future<void> Function(String source)? onRestoreAppData;

  final String? privacyPolicyUrl;
  final String? termsUrl;
  final String? supportUrl;
  final String? websiteUrl;

  bool isCategoryEnabled(KuiSettingsCategory category) {
    if (disabledCategoryIds.contains(category.id)) return false;
    if (enabledCategoryIds.isNotEmpty) {
      return enabledCategoryIds.contains(category.id);
    }
    return true;
  }

  bool isOptionEnabled(KuiSettingsOption option) {
    if (!option.enabled) return false;
    if (disabledOptionIds.contains(option.id)) return false;
    if (enabledOptionIds.isNotEmpty) return enabledOptionIds.contains(option.id);
    return true;
  }

  List<KuiSettingsCategory> get categories {
    final all = <KuiSettingsCategory>[
      ...KuiSettingsDefinitions.common,
      ...customCategories,
    ];
    return all.where(isCategoryEnabled).toList();
  }

  KuiSettingsCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  List<KuiSettingsOption> optionsFor(KuiSettingsCategory category) {
    final options = category.options.where(isOptionEnabled).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return options;
  }

  List<KuiSettingsAction> actionsFor(KuiSettingsCategory category) {
    return category.actions.where(_isActionEnabled).toList();
  }

  bool _isActionEnabled(KuiSettingsAction action) {
    if (disabledOptionIds.contains(action.id)) return false;
    if (enabledOptionIds.isNotEmpty) return enabledOptionIds.contains(action.id);
    return true;
  }

  List<KuiChoice> languageChoices() {
    return <KuiChoice>[
      const KuiChoice(value: 'system', label: 'Sistema'),
      for (final language in languages)
        KuiChoice(
          value: language.code ?? 'system',
          label: language.label,
        ),
    ];
  }

  String? resolveLocale(String? code) {
    if (code == null || code == 'system') return null;
    return languages.any((language) => language.code == code) ? code : null;
  }
}