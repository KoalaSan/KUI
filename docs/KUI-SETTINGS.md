# KUI Settings 0.3.0 — sistema universal de ajustes

`kui_flutter` incluye un sistema común, modular y versionado de ajustes para las
apps K y para futuras aplicaciones. Las apps no duplican pantallas ni controles:
definen un `KuiSettingsProfile` con las categorías/opciones pertinentes y, si
hace falta, categorías propias que reutilizan los mismos componentes.

## Inicio rápido

```dart
import 'package:kui_flutter/kui_flutter.dart';

final profile = KuiSettingsProfile(
  appId: 'knotes',
  appName: 'Knotes',
  version: '0.1.3',
  enabledCategoryIds: {'appearance', 'icons', 'accessibility', 'backup', 'about'},
  // Opciones concretas opcionales:
  // disabledOptionIds: {'privacy.appLock'},
  customCategories: [
    KuiSettingsCategory.custom(
      'notes',
      'Notas',
      options: [
        KuiSettingsOption(
          id: 'notes.autoRename',
          title: 'Renombrar automáticamente',
          kind: KuiSettingKind.toggle,
        ),
      ],
    ),
  ],
  onExportAppData: () async => jsonEncode(...),
  onRestoreAppData: (source) async { ... },
);

final controller = KuiSettingsController(
  profile: profile,
  store: MemorySettingsStore(), // sustituye por shared_preferences/secure storage
);
await controller.load();

MaterialApp(
  builder: (context, child) => KuiSettingsScope(
    controller: controller,
    child: KuiSettingsAccessibility(
      settings: controller.settings,
      child: Material(
        color: kuiSettingsThemeData(
          controller.settings,
          dynamicScheme: dynamicColorScheme,
        ).scaffoldBackgroundColor,
        child: child,
      ),
    ),
  ),
);
```

Para una pantalla completa:

```dart
KuiSettingsScreen(controller: controller);
```

O navegar a una categoría con `KuiSettingsCategoryPage`.

## Qué incluye

- Apariencia y personalización: tres temas completos (Minimalista, E-girl,
  Kawaii), modo claro/oscuro/sistema, rueda de colores, HEX, favoritos,
  recientes, Material You, vista previa y restauración.
- Iconos: forma y tinte (adaptativo/círculo/squircle/redondeado/cuadrado;
  tema/acento/monocromático).
- Idioma, accesibilidad (escala de texto, reducir movimiento, alto contraste),
  notificaciones (incluido horario de silencio), privacidad y seguridad
  (bloqueo, biometría, analítica, informes de fallos), almacenamiento,
  copias de seguridad/importación/exportación, ayuda, licencias, acerca de
  versión/actualizaciones y restablecimiento de preferencias.
- Categorías específicas por app sin duplicar componentes comunes.

## Perfil y filtrado

`KuiSettingsProfile` soporta:

- `enabledCategoryIds` / `disabledCategoryIds`: si `enabled...` no está vacío,
  solo se muestran esas categorías (incluidas las personalizadas).
- `enabledOptionIds` / `disabledOptionIds`: lo mismo a nivel de opción.
- `customCategories`: categorías propias con los mismos `KuiSettingsOption`,
  `KuiSettingsAction` y componentes.
- `languages`, `licenses`, `helpEntries`, `updateChecker`, `storageInfo`,
  callbacks de exportación/restauración y URLs de privacidad/terminos/soporte.

Las apps deben activar únicamente lo que implementan. Por ejemplo, una app sin
notificaciones no debe exponer `notifications.*`; una app sin bloqueo no debe
mostrar `privacy.appLock`.

## Persistencia y migraciones

`KuiSettingsStore` es una interfaz; la app elige `shared_preferences`,
`shared_preferences`/`flutter_secure_storage`, una base de datos o un almacén
en memoria para previews/tests. `KuiSettingsController` persiste cambios en
segundo plano y expone `flush()` si el flujo necesita esperar escritura.

El esquema tiene `schemaVersion` y migraciones declaradas en
`kui_settings_models.dart`. Al cambiar el esquema, añade una migración y
súbela de versión; no sobrescribas datos de usuarios sin migración.

## Integración en una app

1. Crea el perfil con `appId`, versión y las categorías/opciones reales.
2. Inicializa el controlador al arrancar (o en la raíz de la app) y carga el
   almacenamiento.
3. Envuelve el `MaterialApp` con `KuiSettingsScope` y aplica
   `kuiSettingsThemeData` + `KuiSettingsAccessibility`.
4. Expone `KuiSettingsScreen` desde un botón de ajustes; las categorías
   específicas se añaden al perfil, no al catálogo común.
5. Respeta las opciones en la funcionalidad: el cambio de preferencia debe
   modificar el comportamiento (tema, idioma, notificaciones, bloqueo, etc.),
   no solo la pantalla.
6. Añade pruebas de filtrado y de ida/vuelta del respaldo; ejecuta
   `flutter analyze` y `flutter test`.

## Versionado

- `kui_settings_schemaVersion`: version del formato de preferencias.
- `kui_flutter` 0.3.0: sistema de ajustes público.
- Los cambios compatibles se publican como minor; los cambios de esquema o
  comportamiento exigen migración y, si afecta a apps publicadas, revisión de
  actualización.

## Pruebas

`test/kui_settings_test.dart` cubre el catálogo, el filtrado del perfil (incluidas
categorías personalizadas), el round-trip de respaldo y el controlador
(rechazo de opciones deshabilitadas, undo/redo). Las apps deben añadir pruebas
de sus propias categorías y de las integraciones que dependen de ellas.