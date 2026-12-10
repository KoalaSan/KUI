import 'package:flutter/material.dart';

import 'kui_settings_models.dart';

/// Definiciones comunes de categorías y opciones. Las apps pueden filtrar,
/// combinar y añadir categorías sin duplicar pantallas ni controles.
class KuiSettingsDefinitions {
  const KuiSettingsDefinitions._();

  static KuiSettingsOption _toggle(
    String id,
    String title, {
    String? subtitle,
    int order = 0,
  }) {
    return KuiSettingsOption(
      id: id,
      title: title,
      kind: KuiSettingKind.toggle,
      subtitle: subtitle,
      order: order,
    );
  }

  static KuiSettingsOption _choice(
    String id,
    String title,
    List<KuiChoice> choices, {
    String? subtitle,
    int order = 0,
  }) {
    return KuiSettingsOption(
      id: id,
      title: title,
      kind: KuiSettingKind.choice,
      choices: choices,
      subtitle: subtitle,
      order: order,
    );
  }

  static KuiSettingsOption _time(
    String id,
    String title, {
    String? subtitle,
    int order = 0,
  }) {
    return KuiSettingsOption(
      id: id,
      title: title,
      kind: KuiSettingKind.time,
      subtitle: subtitle,
      order: order,
    );
  }

  static KuiSettingsOption _color(String id, String title, {String? subtitle, int order = 0}) {
    return KuiSettingsOption(
      id: id,
      title: title,
      kind: KuiSettingKind.color,
      subtitle: subtitle,
      order: order,
    );
  }

  static final List<KuiSettingsCategory> common = <KuiSettingsCategory>[
    KuiSettingsCategory(
      id: 'appearance',
      title: 'Apariencia',
      subtitle: 'Estilo, modo, acento y vista previa',
      icon: Icons.palette_outlined,
      options: <KuiSettingsOption>[
        _choice(
          'appearance.theme',
          'Estilo visual',
          const <KuiChoice>[
            KuiChoice(value: 'minimal', label: 'Minimalista'),
            KuiChoice(value: 'egirl', label: 'E-girl'),
            KuiChoice(value: 'kawaii', label: 'Kawaii'),
          ],
          subtitle: 'Cambia formas, espacios y composición.',
          order: 0,
        ),
        _choice(
          'appearance.mode',
          'Modo de color',
          const <KuiChoice>[
            KuiChoice(value: 'light', label: 'Claro'),
            KuiChoice(value: 'dark', label: 'Oscuro'),
            KuiChoice(value: 'system', label: 'Sistema'),
          ],
          order: 1,
        ),
        _choice(
          'appearance.accentMode',
          'Fuente del acento',
          const <KuiChoice>[
            KuiChoice(value: 'theme', label: 'Del tema'),
            KuiChoice(value: 'manual', label: 'Personalizado'),
            KuiChoice(value: 'materialYou', label: 'Material You'),
          ],
          subtitle: 'Material You requiere un esquema dinámico de la app.',
          order: 2,
        ),
        _color('appearance.accent', 'Color personalizado', order: 3),
      ],
    ),
    KuiSettingsCategory(
      id: 'icons',
      title: 'Iconos',
      subtitle: 'Forma y tinte de los iconos de la app',
      icon: Icons.apps_outlined,
      options: <KuiSettingsOption>[
        _choice(
          'icons.shape',
          'Formato del icono',
          const <KuiChoice>[
            KuiChoice(value: 'adaptive', label: 'Adaptativo'),
            KuiChoice(value: 'circle', label: 'Círculo'),
            KuiChoice(value: 'squircle', label: 'Squircle'),
            KuiChoice(value: 'rounded', label: 'Esquina redondeada'),
            KuiChoice(value: 'square', label: 'Cuadrado'),
          ],
          order: 0,
        ),
        _choice(
          'icons.tint',
          'Tinte del icono',
          const <KuiChoice>[
            KuiChoice(value: 'theme', label: 'Tema'),
            KuiChoice(value: 'primary', label: 'Acento'),
            KuiChoice(value: 'monochrome', label: 'Monocromático'),
          ],
          order: 1,
        ),
      ],
    ),
    KuiSettingsCategory(
      id: 'language',
      title: 'Idioma',
      subtitle: 'Idioma de la interfaz',
      icon: Icons.language_outlined,
      options: <KuiSettingsOption>[
        _choice(
          'language.locale',
          'Idioma',
          const <KuiChoice>[
            KuiChoice(value: 'system', label: 'Sistema'),
            KuiChoice(value: 'es', label: 'Español'),
            KuiChoice(value: 'en', label: 'English'),
          ],
          subtitle: 'La app debe construir MaterialApp con los locales soportados.',
          order: 0,
        ),
      ],
    ),
    KuiSettingsCategory(
      id: 'accessibility',
      title: 'Accesibilidad',
      subtitle: 'Escala de texto, movimiento y contraste',
      icon: Icons.accessibility_new,
      options: <KuiSettingsOption>[
        _choice(
          'accessibility.textScale',
          'Escala de texto',
          const <KuiChoice>[
            KuiChoice(value: 'compact', label: 'Compacta'),
            KuiChoice(value: 'small', label: 'Pequeña'),
            KuiChoice(value: 'standard', label: 'Estándar'),
            KuiChoice(value: 'large', label: 'Grande'),
            KuiChoice(value: 'larger', label: 'Extra grande'),
            KuiChoice(value: 'extraLarge', label: 'Muy grande'),
          ],
          order: 0,
        ),
        _toggle('accessibility.reduceMotion', 'Reducir movimiento',
            subtitle: 'Desactiva animaciones y transiciones.', order: 1),
        _toggle('accessibility.highContrast', 'Alto contraste',
            subtitle: 'Refuerza bordes y colores de texto.', order: 2),
      ],
    ),
    KuiSettingsCategory(
      id: 'notifications',
      title: 'Notificaciones',
      subtitle: 'Avisos, sonido y horario de silencio',
      icon: Icons.notifications_outlined,
      options: <KuiSettingsOption>[
        _toggle('notifications.enabled', 'Notificaciones', order: 0),
        _toggle('notifications.sound', 'Sonido', order: 1),
        _toggle('notifications.vibration', 'Vibración', order: 2),
        _toggle('notifications.quietHours', 'Horario de silencio',
            subtitle: 'No mostrar avisos dentro del rango indicado.', order: 3),
        _time('notifications.quietStart', 'Desde', order: 4),
        _time('notifications.quietEnd', 'Hasta', order: 5),
      ],
    ),
    KuiSettingsCategory(
      id: 'privacy',
      title: 'Privacidad y seguridad',
      subtitle: 'Cierre de sesión, datos y analítica',
      icon: Icons.shield_outlined,
      options: <KuiSettingsOption>[
        _toggle('privacy.appLock', 'Bloqueo de app',
            subtitle: 'Exige desbloqueo al abrir o al volver.', order: 0),
        _toggle('privacy.biometric', 'Desbloqueo biométrico',
            subtitle: 'Requiere bloqueo de app activado.', order: 1),
        _choice(
          'privacy.autoLock',
          'Bloqueo automático',
          const <KuiChoice>[
            KuiChoice(value: '1', label: '1 minuto'),
            KuiChoice(value: '5', label: '5 minutos'),
            KuiChoice(value: '15', label: '15 minutos'),
            KuiChoice(value: '30', label: '30 minutos'),
            KuiChoice(value: '60', label: '1 hora'),
          ],
          order: 2,
        ),
        _toggle('privacy.hideContent', 'Ocultar contenido cuando esté bloqueada',
            order: 3),
        _toggle('privacy.analytics', 'Analítica de producto',
            subtitle: 'La app debe respetar esta opción antes de enviar datos.',
            order: 4),
        _toggle('privacy.crashReporting', 'Informes de fallos', order: 5),
        _toggle('privacy.shareUsage', 'Compartir datos de uso', order: 6),
      ],
    ),
    KuiSettingsCategory(
      id: 'storage',
      title: 'Almacenamiento',
      subtitle: 'Descargas offline y límites de caché',
      icon: Icons.storage_outlined,
      options: <KuiSettingsOption>[
        _toggle('storage.autoOffline', 'Descargas offline automáticas',
            order: 0),
        _choice(
          'storage.cacheLimitMb',
          'Límite de caché',
          const <KuiChoice>[
            KuiChoice(value: '64', label: '64 MB'),
            KuiChoice(value: '128', label: '128 MB'),
            KuiChoice(value: '256', label: '256 MB'),
            KuiChoice(value: '512', label: '512 MB'),
            KuiChoice(value: '1024', label: '1 GB'),
          ],
          order: 1,
        ),
        _choice(
          'storage.offlineLimitMb',
          'Límite offline',
          const <KuiChoice>[
            KuiChoice(value: '256', label: '256 MB'),
            KuiChoice(value: '512', label: '512 MB'),
            KuiChoice(value: '1024', label: '1 GB'),
            KuiChoice(value: '2048', label: '2 GB'),
            KuiChoice(value: '4096', label: '4 GB'),
          ],
          order: 2,
        ),
      ],
    ),
    KuiSettingsCategory(
      id: 'backup',
      title: 'Copia de seguridad',
      subtitle: 'Exportar, importar y restaurar ajustes',
      icon: Icons.backup_outlined,
      options: <KuiSettingsOption>[],
    ),
    KuiSettingsCategory(
      id: 'help',
      title: 'Ayuda',
      subtitle: 'Guía y soporte',
      icon: Icons.help_outline,
      options: <KuiSettingsOption>[],
    ),
    KuiSettingsCategory(
      id: 'licenses',
      title: 'Licencias',
      subtitle: 'Atribuciones y licencias',
      icon: Icons.description_outlined,
      options: <KuiSettingsOption>[],
    ),
    KuiSettingsCategory(
      id: 'about',
      title: 'Acerca de',
      subtitle: 'Versión, actualizaciones y legal',
      icon: Icons.info_outline,
      options: <KuiSettingsOption>[],
    ),
  ];

  static KuiSettingsCategory? categoryById(String id) {
    for (final category in common) {
      if (category.id == id) return category;
    }
    return null;
  }
}