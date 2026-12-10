import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../kui_accent_picker.dart';
import '../kui_theme.dart';
import 'kui_settings_controller.dart';
import 'kui_settings_models.dart';
import 'kui_settings_profile.dart';
import 'kui_settings_theme.dart';

/// Diálogo de selección de una opción de tipo choice.
Future<String?> showKuiChoiceDialog(
  BuildContext context, {
  required String title,
  required List<KuiChoice> choices,
  String? selected,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final choice in choices)
              ListTile(
                leading: choice.icon == null ? null : Icon(choice.icon),
                title: Text(choice.label),
                subtitle: choice.subtitle == null ? null : Text(choice.subtitle!),
                trailing: choice.value == selected
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.of(dialogContext).pop(choice.value),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}

Future<String?> showKuiTextDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String initial,
  String? Function(String)? validator,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder()),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (validator != null && validator(value) != null) return;
              Navigator.of(dialogContext).pop(value);
            },
            child: const Text('Aplicar'),
          ),
        ],
      );
    },
  ).whenComplete(controller.dispose);
}

/// Fila genérica de ajustes. Soporta interruptor, elección, texto, número,
/// hora y color; las categorías personalizadas usan los mismos componentes.
class KuiSettingTile extends StatelessWidget {
  const KuiSettingTile({
    super.key,
    required this.option,
    required this.settings,
    required this.controller,
    this.dynamicScheme,
  });

  final KuiSettingsOption option;
  final KuiSettings settings;
  final KuiSettingsController controller;
  final ColorScheme? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    final subtitle = option.subtitle ?? option.helpText;
    switch (option.kind) {
      case KuiSettingKind.toggle:
        return SwitchListTile(
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          value: _boolValue(option.id),
          onChanged: controller.profile.isOptionEnabled(option)
              ? (value) => controller.setSetting(option.id, value)
              : null,
        );
      case KuiSettingKind.choice:
        return ListTile(
          leading: _LeadingFor(option.id),
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Text(
            _displayValue(option, settings),
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => _choose(context),
        );
      case KuiSettingKind.text:
        return ListTile(
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Text(
            _displayValue(option, settings),
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => _text(context),
        );
      case KuiSettingKind.number:
        return ListTile(
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Text(
            _displayValue(option, settings),
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => _text(context),
        );
      case KuiSettingKind.time:
        return ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Text(_displayValue(option, settings)),
          onTap: () => _time(context),
        );
      case KuiSettingKind.color:
        return ListTile(
          leading: _ColorLead(settings: settings),
          title: Text(option.title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Text(
            settings.accentMode == KuiAccentMode.manual
                ? kuiColorToHex(settings.accent ?? const Color(0xFF315C55))
                : settings.accentMode.label,
          ),
          onTap: () => _color(context),
        );
    }
  }

  bool _boolValue(String id) {
    return switch (id) {
      'notifications.enabled' => settings.notificationsEnabled,
      'notifications.sound' => settings.notificationSound,
      'notifications.vibration' => settings.notificationVibration,
      'notifications.quietHours' => settings.quietHours,
      'privacy.appLock' => settings.appLockEnabled,
      'privacy.biometric' => settings.biometricUnlock,
      'privacy.hideContent' => settings.hideContentWhenLocked,
      'privacy.analytics' => settings.analyticsEnabled,
      'privacy.crashReporting' => settings.crashReportingEnabled,
      'privacy.shareUsage' => settings.shareUsageData,
      'storage.autoOffline' => settings.autoOffline,
      'accessibility.reduceMotion' => settings.reduceMotion,
      'accessibility.highContrast' => settings.highContrast,
      _ => false,
    };
  }

  Future<void> _choose(BuildContext context) async {
    final value = await showKuiChoiceDialog(
      context,
      title: option.title,
      choices: _choices(option),
      selected: _choiceValue(option.id),
    );
    if (value != null) controller.setSetting(option.id, value);
  }

  Future<void> _text(BuildContext context) async {
    final value = await showKuiTextDialog(
      context,
      title: option.title,
      hint: option.subtitle ?? 'Texto',
      initial: _displayValue(option, settings),
    );
    if (value != null && value.isNotEmpty) controller.setSetting(option.id, value);
  }

  Future<void> _time(BuildContext context) async {
    final current = _displayValue(option, settings);
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: parts.length == 2 ? int.tryParse(parts[0]) ?? 0 : 0,
      minute: parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    controller.setSetting(option.id, value);
  }

  Future<void> _color(BuildContext context) async {
    final selection = await showKuiAccentPicker(
      context,
      initialMode: settings.accentMode,
      initialColor: settings.accent,
      favorites: settings.favoriteAccents,
      recent: settings.recentAccents,
      dynamicScheme: dynamicScheme,
    );
    if (selection == null) return;
    controller.setAccent(
      selection.mode,
      selection.color,
      selection.favorites,
      selection.recent,
    );
  }

  List<KuiChoice> _choices(KuiSettingsOption option) {
    if (option.id == 'language.locale') {
      return controller.profile.languageChoices();
    }
    return option.choices;
  }

  String _choiceValue(String id) {
    return switch (id) {
      'appearance.theme' => settings.theme.name,
      'appearance.mode' => settings.mode.name,
      'appearance.accentMode' => settings.accentMode.name,
      'icons.shape' => settings.iconShape.name,
      'icons.tint' => settings.iconTint.name,
      'language.locale' => settings.locale ?? 'system',
      'accessibility.textScale' => settings.textScale.name,
      'privacy.autoLock' => settings.autoLockMinutes.toString(),
      'storage.cacheLimitMb' => settings.cacheLimitMb.toString(),
      'storage.offlineLimitMb' => settings.offlineLimitMb.toString(),
      _ => settings.values[id]?.toString() ?? '',
    };
  }

  String _displayValue(KuiSettingsOption option, KuiSettings settings) {
    if (option.valueBuilder != null) return option.valueBuilder!(settings);
    if (option.id == 'appearance.accent') {
      if (settings.accentMode == KuiAccentMode.materialYou) return 'Material You';
      if (settings.accentMode == KuiAccentMode.manual) {
        return kuiColorToHex(settings.accent ?? const Color(0xFF315C55));
      }
      return 'Del tema';
    }
    if (option.id == 'language.locale') {
      if (settings.locale == null) return 'Sistema';
      for (final language in controller.profile.languages) {
        if (language.code == settings.locale) return language.label;
      }
      return settings.locale ?? '';
    }
    if (option.id == 'privacy.autoLock') {
      final minutes = settings.autoLockMinutes;
      return '${minutes} ${minutes == 1 ? 'minuto' : 'minutos'}';
    }
    if (option.id == 'storage.cacheLimitMb') return '${settings.cacheLimitMb} MB';
    if (option.id == 'storage.offlineLimitMb') return '${settings.offlineLimitMb} MB';
    if (option.id == 'notifications.quietStart' ||
        option.id == 'notifications.quietEnd') {
      return _displayValueById(option.id, settings);
    }
    final raw = settings.values[option.id];
    return raw?.toString() ?? '';
  }

  String _displayValueById(String id, KuiSettings settings) {
    return switch (id) {
      'notifications.quietStart' => settings.quietStart,
      'notifications.quietEnd' => settings.quietEnd,
      _ => settings.values[id]?.toString() ?? '',
    };
  }
}

class _LeadingFor extends StatelessWidget {
  const _LeadingFor(this.id);

  final String id;

  @override
  Widget build(BuildContext context) {
    return Icon(
      switch (id) {
        'appearance.theme' => Icons.brush_outlined,
        'appearance.mode' => Icons.dark_mode,
        'appearance.accentMode' => Icons.colorize,
        'icons.shape' => Icons.apps_outlined,
        'icons.tint' => Icons.palette_outlined,
        'language.locale' => Icons.language,
        'accessibility.textScale' => Icons.text_fields,
        'accessibility.reduceMotion' => Icons.animation,
        'accessibility.highContrast' => Icons.contrast,
        'privacy.autoLock' => Icons.lock,
        'storage.cacheLimitMb' => Icons.delete_sweep_outlined,
        'storage.offlineLimitMb' => Icons.download_done_outlined,
        _ => Icons.tune,
      },
    );
  }
}

class _ColorLead extends StatelessWidget {
  const _ColorLead({required this.settings});

  final KuiSettings settings;

  @override
  Widget build(BuildContext context) {
    final color = settings.accentMode == KuiAccentMode.manual
        ? settings.accent ?? const Color(0xFF315C55)
        : settings.accentMode == KuiAccentMode.materialYou
            ? (Theme.of(context).colorScheme.primary)
            : Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
      ),
    );
  }
}

class KuiActionTile extends StatelessWidget {
  const KuiActionTile({super.key, required this.action});

  final KuiSettingsAction action;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: action.icon == null
          ? Icon(action.destructive ? Icons.warning_amber_rounded : Icons.touch_app)
          : Icon(action.icon),
      title: Text(
        action.title,
        style: action.destructive
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
      subtitle: action.subtitle == null ? null : Text(action.subtitle!),
      onTap: () => action.onAction(),
    );
  }
}

/// Vista genérica de una categoría: opciones, acciones y paneles especializados.
class KuiSettingsCategoryView extends StatelessWidget {
  const KuiSettingsCategoryView({
    super.key,
    required this.category,
    required this.controller,
    this.dynamicScheme,
  });

  final KuiSettingsCategory category;
  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return _KuiSettingsCategoryContent(
          category: category,
          controller: controller,
          dynamicScheme: dynamicScheme,
        );
      },
    );
  }
}

class _KuiSettingsCategoryContent extends StatelessWidget {
  const _KuiSettingsCategoryContent({
    required this.category,
    required this.controller,
    required this.dynamicScheme,
  });

  final KuiSettingsCategory category;
  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    switch (category.id) {
      case 'backup':
        return KuiBackupPanel(controller: controller, profile: controller.profile);
      case 'help':
        return KuiHelpPanel(profile: controller.profile);
      case 'licenses':
        return KuiLicensesPanel(profile: controller.profile);
      case 'about':
        return KuiAboutPanel(controller: controller, profile: controller.profile);
    }
    final options = controller.profile.optionsFor(category);
    final actions = controller.profile.actionsFor(category);
    if (options.isEmpty && actions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Esta categoría no tiene opciones configuradas.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (category.id == 'appearance')
          _AppearanceTools(
            controller: controller,
            dynamicScheme: dynamicScheme,
          ),
        if (category.subtitle != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              category.subtitle!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        for (final option in options)
          KuiSettingTile(
            option: option,
            settings: controller.settings,
            controller: controller,
            dynamicScheme: dynamicScheme?.call(),
          ),
        for (final action in actions)
          KuiActionTile(action: action),
        if (options.isNotEmpty || actions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _resetCategory(context),
              icon: const Icon(Icons.restore),
              label: const Text('Restablecer esta categoría'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _resetCategory(BuildContext context) async {
    final confirmed = await showKuiConfirm(
      context,
      title: 'Restablecer categoría',
      body: 'Se restaurarán las opciones de ${category.title} y se conservarán '
          'los valores específicos de la app.',
      confirmLabel: 'Restablecer',
      destructive: true,
    );
    if (confirmed) controller.reset(categoryId: category.id);
  }
}

/// Inicio de la plataforma de ajustes: lista de categorías y acceso a cada una.
class KuiSettingsHome extends StatelessWidget {
  const KuiSettingsHome({
    super.key,
    required this.controller,
    this.dynamicScheme,
  });

  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    final categories = controller.profile.categories;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (categories.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(child: Text('No hay ajustes disponibles para esta app.')),
          )
        else ...[
          for (final category in categories)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(category.icon ?? Icons.tune),
                title: Text(category.title),
                subtitle: Text(
                  category.subtitle ??
                      '${controller.profile.optionsFor(category).length} ajustes',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => KuiSettingsCategoryPage(
                      category: category,
                      controller: controller,
                      dynamicScheme: dynamicScheme,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restablecer preferencias'),
              subtitle: const Text('Vuelve a los valores por defecto; conserva los datos de la app.'),
              onTap: () => _resetAll(context),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _resetAll(BuildContext context) async {
    final confirmed = await showKuiConfirm(
      context,
      title: 'Restablecer todas las preferencias',
      body: 'Se restaurarán el estilo, el modo, el acento, el idioma, la '
          'accesibilidad, las notificaciones, la privacidad y el almacenamiento. '
          'Los datos de la app y sus valores personalizados se conservan.',
      confirmLabel: 'Restablecer todo',
      destructive: true,
    );
    if (confirmed) controller.reset();
  }
}

/// Pantalla completa de ajustes. Usar dentro de una app con MaterialApp/Navigator.
class KuiSettingsScreen extends StatelessWidget {
  const KuiSettingsScreen({
    super.key,
    required this.controller,
    this.dynamicScheme,
    this.title = 'Ajustes',
  });

  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: KuiSettingsHome(controller: controller, dynamicScheme: dynamicScheme),
    );
  }
}

/// Página de una categoría con navegación de vuelta.
class KuiSettingsCategoryPage extends StatelessWidget {
  const KuiSettingsCategoryPage({
    super.key,
    required this.category,
    required this.controller,
    this.dynamicScheme,
  });

  final KuiSettingsCategory category;
  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: KuiSettingsCategoryView(
        category: category,
        controller: controller,
        dynamicScheme: dynamicScheme,
      ),
    );
  }
}

Future<bool> showKuiConfirm(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'Aceptar',
  String cancelLabel = 'Cancelar',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

class KuiBackupPanel extends StatelessWidget {
  const KuiBackupPanel({super.key, required this.controller, required this.profile});

  final KuiSettingsController controller;
  final KuiSettingsProfile profile;

  Future<void> _export(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: controller.exportBackup()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copia de ajustes en el portapapeles.')),
    );
  }

  Future<void> _import(BuildContext context) async {
    final confirmed = await showKuiConfirm(
      context,
      title: 'Restaurar copia',
      body: 'Se reemplazarán los ajustes actuales por los de la copia. '
          'Los datos de la app se conservan.',
      confirmLabel: 'Restaurar',
      destructive: true,
    );
    if (!confirmed) return;
    final source = await showKuiTextDialog(
      context,
      title: 'Pegar copia',
      hint: 'Pegar el JSON de la copia',
      initial: '',
    );
    if (source == null || source.trim().isEmpty) return;
    final result = controller.importBackup(source);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (result.applied) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Copia restaurada correctamente.')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(result.error ?? 'No se pudo restaurar la copia.')),
      );
    }
  }

  Future<void> _exportAppData(BuildContext context) async {
    final exporter = profile.onExportAppData;
    if (exporter == null) return;
    final data = await exporter();
    if (data == null) return;
    await Clipboard.setData(ClipboardData(text: data));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos de la app en el portapapeles.')),
    );
  }

  Future<void> _restoreAppData(BuildContext context) async {
    final restorer = profile.onRestoreAppData;
    if (restorer == null) return;
    final source = await showKuiTextDialog(
      context,
      title: 'Pegar datos de la app',
      hint: 'Pegar el JSON exportado por la app',
      initial: '',
    );
    if (source == null || source.trim().isEmpty) return;
    await restorer(source);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos de la app restaurados.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Copia de seguridad y restauración',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'La copia incluye solo los ajustes de KUI. Los datos de la app los '
          'controla la aplicación mediante sus propias callbacks.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: const Text('Exportar ajustes'),
          subtitle: const Text('Copia el JSON al portapapeles.'),
          onTap: () => _export(context),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: const Text('Importar ajustes'),
          subtitle: const Text('Pega el JSON de una copia y restáuralo.'),
          onTap: () => _import(context),
        ),
        if (profile.onExportAppData != null)
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Exportar datos de la app'),
            subtitle: const Text('Usa el adaptador de exportación de la app.'),
            onTap: () => _exportAppData(context),
          ),
        if (profile.onRestoreAppData != null)
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: const Text('Restaurar datos de la app'),
            subtitle: const Text('Pega el JSON exportado por la app.'),
            onTap: () => _restoreAppData(context),
          ),
        const SizedBox(height: 16),
        Text(
          'Formato: versión de esquema y metadatos. El sistema rechaza esquemas '
          'futuros y aplica migraciones para versiones anteriores.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class KuiHelpPanel extends StatelessWidget {
  const KuiHelpPanel({super.key, required this.profile});

  final KuiSettingsProfile profile;

  @override
  Widget build(BuildContext context) {
    if (profile.helpEntries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No hay entradas de ayuda configuradas.'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final entry in profile.helpEntries)
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(entry.title),
              subtitle: entry.body == null ? null : Text(entry.body!),
              trailing: entry.url == null ? null : const Icon(Icons.open_in_new),
              onTap: () => _showEntry(context, entry),
            ),
          ),
      ],
    );
  }

  void _showEntry(BuildContext context, KuiHelpEntry entry) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.body != null) Text(entry.body!),
            if (entry.url != null) ...[
              const SizedBox(height: 12),
              SelectableText(entry.url!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class KuiLicensesPanel extends StatelessWidget {
  const KuiLicensesPanel({super.key, required this.profile});

  final KuiSettingsProfile profile;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final license in profile.licenses)
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(license.name),
              subtitle: license.url == null ? null : Text(license.url!),
              onTap: () => _showLicense(context, license),
            ),
          ),
      ],
    );
  }

  void _showLicense(BuildContext context, KuiLicense license) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(license.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (license.text != null) Text(license.text!),
              if (license.url != null) ...[
                const SizedBox(height: 12),
                SelectableText(license.url!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class KuiAboutPanel extends StatelessWidget {
  const KuiAboutPanel({super.key, required this.controller, required this.profile});

  final KuiSettingsController controller;
  final KuiSettingsProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.appName, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('Versión ${profile.version}'),
                if (profile.buildNumber != null) Text('Build ${profile.buildNumber}'),
                if (profile.packageName != null) Text(profile.packageName!),
                const SizedBox(height: 8),
                Text('KUI ${profile.kuiVersion}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (profile.websiteUrl != null ||
            profile.privacyPolicyUrl != null ||
            profile.termsUrl != null ||
            profile.supportUrl != null)
          Card(
            child: Column(
              children: [
                if (profile.websiteUrl != null)
                  ListTile(
                    leading: const Icon(Icons.public),
                    title: const Text('Sitio web'),
                    onTap: () => _showUrl(context, profile.websiteUrl!),
                  ),
                if (profile.privacyPolicyUrl != null)
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Política de privacidad'),
                    onTap: () => _showUrl(context, profile.privacyPolicyUrl!),
                  ),
                if (profile.termsUrl != null)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Términos'),
                    onTap: () => _showUrl(context, profile.termsUrl!),
                  ),
                if (profile.supportUrl != null)
                  ListTile(
                    leading: const Icon(Icons.support_agent),
                    title: const Text('Soporte'),
                    onTap: () => _showUrl(context, profile.supportUrl!),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cloud_download_outlined),
                title: const Text('Comprobar actualizaciones'),
                subtitle: const Text('Consulta la última versión publicada por la app.'),
                onTap: profile.updateChecker == null
                    ? null
                    : () => _checkUpdate(context),
              ),
              if (profile.updateChecker == null)
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Sin verificador configurado'),
                  subtitle: Text('Añade un KuiUpdateChecker al perfil para habilitar esta acción.'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _checkUpdate(BuildContext context) async {
    final checker = profile.updateChecker;
    if (checker == null) return;
    final result = await checker.check();
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Actualizaciones'),
        content: Text(
          result.error ??
              (result.upToDate
                  ? 'Tienes la última versión.'
                  : 'Hay una versión disponible: ${result.latestVersion ?? 'desconocida'}'),
        ),
        actions: [
          if (result.releaseUrl != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(result.releaseUrl),
              child: const Text('Ver release'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showUrl(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enlace'),
        content: SelectableText(url),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _AppearanceTools extends StatelessWidget {
  const _AppearanceTools({required this.controller, this.dynamicScheme});

  final KuiSettingsController controller;
  final ColorScheme? Function()? dynamicScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => showKuiThemePreview(
              context,
              controller.settings,
              dynamicScheme: dynamicScheme?.call(),
            ),
            icon: const Icon(Icons.preview),
            label: const Text('Vista previa'),
          ),
          TextButton.icon(
            onPressed: controller.canUndo ? controller.undo : null,
            icon: const Icon(Icons.undo),
            label: const Text('Deshacer'),
          ),
          TextButton.icon(
            onPressed: controller.canRedo ? controller.redo : null,
            icon: const Icon(Icons.redo),
            label: const Text('Rehacer'),
          ),
        ],
      ),
    );
  }
}

/// Abre una vista previa del tema actual con botones, tarjetas, campos y
/// controles representativos. Los cambios de ajuste ya son en vivo; esta
/// vista sirve para comprobar composición y contraste antes de cerrar.
Future<void> showKuiThemePreview(
  BuildContext context,
  KuiSettings settings, {
  ColorScheme? dynamicScheme,
}) {
  final theme = kuiSettingsThemeData(
    settings,
    dynamicScheme: dynamicScheme,
  );
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Theme(
          data: theme,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Vista previa · ${KuiThemeDefinitions.of(settings.theme).name}',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${settings.mode.label} · '
                '${settings.accentMode.label}'
                '${settings.accent != null ? ' · ${kuiColorToHex(settings.accent!)}' : ''}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: () {}, child: const Text('Botón primario')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () {},
                      child: const Text('Tonal'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Contorno'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tarjeta KUI'),
                      SizedBox(height: 4),
                      Text(
                        'Superficie, tipografía y radios derivados del estilo.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Campo de ejemplo',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Checkbox(value: true, onChanged: null),
                  SizedBox(width: 8),
                  Expanded(child: Text('Control de ejemplo')),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: const [
                  ChoiceChip(label: Text('Seleccionado'), selected: true),
                  ChoiceChip(label: Text('Alternativa'), selected: false),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}