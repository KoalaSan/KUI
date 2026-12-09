# Adaptadores versionados de KUI

KUI v0.2.0 separa el diseño de los mecanismos de integración:

- **Compose**: `adapters/compose` es un Android library versionado (`com.koalasa.kui:compose:0.2.0`). Expone `KuiTheme`, `KuiColorPicker`, `KuiCard`, `KuiSettingsRow`, `KuiLoading`, `KuiEmptyState`, `KuiErrorState`, `KuiStyleSelector` y `KuiModeSelector`.
- **Flutter**: `packages/kui_flutter` es un paquete Dart versionado (`kui_flutter 0.2.0`). Expone `KuiTheme`, `KuiStyle`, `KuiMode`, `kuiMetrics`, `KuiCard`, `KuiSettingsRow`, `KuiLoading`, `KuiEmptyState`, `KuiErrorState`, `KuiStyleSelector`, `KuiModeSelector` y `KuiColorPicker`.
- **Views**: `adapters/android-views/kui_attrs.xml` conserva el atributo de estilo y el target táctil para layouts clásicos.

## Compilar el adapter Compose

Requiere JDK 17 y Android SDK. El wrapper de KUI usa Gradle 8.10.2 y AGP 8.7.3:

```bash
export JAVA_HOME=/path/to/jdk-17
./gradlew :adapters:compose:assembleRelease
```

El resultado es un AAR en `adapters/compose/build/outputs/aar/`.

## Probar el paquete Flutter

```bash
cd packages/kui_flutter
flutter pub get
flutter test
flutter analyze
```

## Mecanismo reproducible en las apps

1. Cada app añade KUI como submódulo Git fijado a un commit concreto (no a `main` móvil):
   `git submodule add https://github.com/KoalaSan/KUI.git third_party/kui`
   y registra el commit exacto en `.gitmodules`/índice.
2. Para Compose, la app incluye el submódulo como build compuesto y depende del artifact `com.koalasa.kui:compose:0.2.0`.
3. Para Flutter, la app declara `kui_flutter` como dependencia Git con `ref` del commit/tag concreto y `path: packages/kui_flutter`.
4. Actualizar un adaptador es un commit explícito de la app que avanza el puntero del submódulo o el `ref`; no se arrastra `main` sin revisión.

La versión del diseño sigue siendo 0.2.0. Los commits de empaquetado (`adapters/compose` con Gradle y `packages/kui_flutter`) no cambian tokens ni colores.

## Licencia

Apache-2.0 para tokens, adaptadores y recursos originales. Las apps consumidoras conservan sus propias licencias y noticias.