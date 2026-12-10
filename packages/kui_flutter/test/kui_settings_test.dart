import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kui_flutter/kui_flutter.dart';

void main() {
  test('KUI settings catalog covers the common areas', () {
    final ids = KuiSettingsDefinitions.common.map((c) => c.id).toSet();
    for (final id in {
      'appearance',
      'icons',
      'language',
      'accessibility',
      'notifications',
      'privacy',
      'storage',
      'backup',
      'help',
      'licenses',
      'about',
    }) {
      expect(ids, contains(id), reason: 'Falta la categoría $id');
    }

    final appearance = KuiSettingsDefinitions.categoryById('appearance')!;
    final theme = appearance.options.firstWhere((o) => o.id == 'appearance.theme');
    expect(theme.choices.map((c) => c.value), containsAll(['minimal', 'egirl', 'kawaii']));
  });

  test('KUI settings profile filters categories/options and supports custom ones', () {
    final custom = KuiSettingsCategory.custom(
      'app',
      'App',
      options: const [
        KuiSettingsOption(
          id: 'app.share',
          title: 'Compartir',
          kind: KuiSettingKind.toggle,
        ),
      ],
    );
    final profile = KuiSettingsProfile(
      appId: 'test',
      enabledCategoryIds: const {'appearance', 'app'},
      disabledOptionIds: const {'appearance.theme'},
      customCategories: [custom],
    );

    final ids = profile.categories.map((c) => c.id).toSet();
    expect(ids, containsAll({'appearance', 'app'}));
    expect(ids, isNot(contains('language')));

    final appearance = profile.categoryById('appearance')!;
    expect(profile.optionsFor(appearance).map((o) => o.id), isNot(contains('appearance.theme')));
    expect(profile.optionsFor(custom).map((o) => o.id), contains('app.share'));
  });

  test('KUI settings backup round-trip preserves theme and accents', () {
    final original = KuiSettings(
      theme: KuiStyle.egirl,
      mode: KuiMode.dark,
      accent: const Color(0xFF7A2C91),
      favoriteAccents: const [Color(0xFFE91E63)],
      recentAccents: const [Color(0xFF009688)],
    );

    final restored = KuiSettings.fromBackupJson(original.toBackupJson());
    expect(restored.theme, original.theme);
    expect(restored.mode, original.mode);
    expect(restored.accent, original.accent);
    expect(restored.favoriteAccents, original.favoriteAccents);
    expect(restored.recentAccents, original.recentAccents);
  });

  test('KUI settings controller enforces profile and supports undo/redo', () {
    final profile = KuiSettingsProfile(
      appId: 'test',
      disabledOptionIds: const {'appearance.theme'},
    );
    final controller = KuiSettingsController(profile: profile);
    addTearDown(controller.dispose);

    expect(controller.setSetting('appearance.theme', 'kawaii'), isFalse);
    expect(controller.setSetting('appearance.mode', 'dark'), isTrue);
    expect(controller.settings.mode, KuiMode.dark);

    expect(controller.undo(), isTrue);
    expect(controller.settings.mode, KuiMode.system);
    expect(controller.redo(), isTrue);
    expect(controller.settings.mode, KuiMode.dark);
  });
}