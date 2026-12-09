# Progreso KUI

## 2026-12-09 — v0.2.0

- Tokens actualizados a v0.2.0 con tipografía, elevación, foco, estado, movimiento y valores base de componentes.
- Adaptador Compose real: `KuiTheme` (estilo/modo/acento/Material You), `kuiColorScheme`, `kuiMetrics`, `kuiShapes`, `KuiMotion`.
- Componentes Compose: `KuiCard`, `KuiSettingsRow`, `KuiLoading`, `KuiEmptyState`, `KuiErrorState`, `KuiStyleSelector`, `KuiModeSelector`.
- Selector de color completo: `KuiColorPicker` con HEX validado, rueda HSV arrastrable, favoritos, recientes, Material You, vista previa y restablecimiento.
- Documentación actualizada: `docs/THEMES.md`, `docs/COMPONENTS.md`, `catalog.md`, `START_HERE.md` y `README.md`.
- Hoja visual `icons-sheet.html` con los ocho SVG por app y el recurso Play; PNG 512/1024 de Play generados con `rsvg-convert`.
- Plantillas Android de ícono adaptativo: foreground, fondo y monochrome, con guía de `mipmap-anydpi-v26`.
- Validación: JSON de tokens y todos los SVG parsean como XML; hoja de iconos generada.
- Compilación Kotlin real: `kotlinc 2.4.21` sobre los tres adaptadores Compose con el classpath de Compose del workspace (`-Xno-inline` por mezcla de versiones del caché); genera `/tmp/kui.jar` sin errores.
- Integración verificada en Knotes v0.1.1 y Kloset v0.1.0-alpha.3 (geometría KUI, build/test y release).
- Matriz de cumplimiento detallada en `docs/COMPLIANCE.md`, incluye bloqueos de Kgallery, KPDF, Enforma y Kmed.
- Adaptadores versionados: `adapters/compose` (Android library AAR) y `packages/kui_flutter` (paquete Dart con pruebas). Ver `docs/ADAPTERS.md`.
- Build real del adapter Compose: `./gradlew :adapters:compose:assembleRelease` OK (AAR).
- Test real del paquete Flutter: `flutter test` 4/4 OK.

## Bloqueos y alcance

- Kalarm, Ktransfer, Kgallery, KPDF Studio y Enforma tienen integración KUI pendiente o bloqueada por toolchain; están detallados en `catalog.md`.
- KPDF Studio falta Flutter/NDK 29/JDK 21/cargo-ndk; Kgallery falta Flutter SDK; Enforma requiere alinear Gradle 9.1 con el wrapper 8.9.
- El repo Kmed es un snapshot incompleto (21 archivos de origen) y no se considera app completa para release.
- No se publican APK desde KUI; cada app conserva su firma, versionCode y workflow.