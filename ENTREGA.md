# Entrega final — Ecosistema K (2026-12-09)

## KUI

- Versión: **v0.2.0** (etiqueta y release publicados).
- Repositorio: https://github.com/KoalaSan/KUI
- Release: https://github.com/KoalaSan/KUI/releases/tag/v0.2.0
- Hoja visual de iconos: https://github.com/KoalaSan/KUI/blob/main/icons-sheet.html
- Matriz de cumplimiento: https://github.com/KoalaSan/KUI/blob/main/docs/COMPLIANCE.md
- Guía de arranque: https://github.com/KoalaSan/KUI/blob/main/START_HERE.md

KUI incluye tokens v0.2.0, adaptador Compose compilable, componentes, selector HEX/HSV/favoritos/recientes/Material You/vista previa, 8 SVG por app, PNG Play 512/1024 y plantillas adaptativas/monocróticas.

## Aplicaciones publicadas en esta ejecución

| App | Release | APK / SHA-256 | Evidencia |
|---|---|---|---|
| Knotes | https://github.com/KoalaSan/Knotes/releases/tag/v0.1.1 | `knotes-0.1.1.apk` · `9351b4dd94cf920a712ba4dc92615b32b5e8c926be5178300d5445d44646c38f` | Build OK; 1 suite, 0 fallos; paquete `com.opennotes`, versionCode 17 |
| Kloset | https://github.com/KoalaSan/Kloset/releases/tag/v0.1.0-alpha.3 | `kloset-0.1.0-alpha.3.apk` · `0ad3bb55ef067fd9cb56e20d03f821ebee391b9a5b4d4315cb9ff2eb3b99b29a` | Build OK; 96 tests, 0 fallos; `app.kloset.wardrobe`, versionCode 3 |
| Krutinas | https://github.com/KoalaSan/krutinas/releases/tag/v2.0.0-dev.8 | `krutinas-2.0.0-dev.8.apk` · `fa34608995a9520e6f929bc1759cb2160615a7136536749d9ad3114774dd5647` | Build/lint/test OK; 27 tests, 0 fallos; `com.krutinas.app`, versionCode 8 |
| KUI | https://github.com/KoalaSan/KUI/releases/tag/v0.2.0 | source zip, icon sheet y tokens | JSON/SVG/XML válidos; Kotlin Compose compila |

## Ya publicadas antes / verificadas sin cambios

| App | Release | Nota |
|---|---|---|
| Kdiary | https://github.com/KoalaSan/kdiary/releases/tag/v2.2.2-clean | Build/test/lint previos; no se repitió auditoría |
| Kalarm | https://github.com/KoalaSan/Kalarm/releases/tag/v0.1.0-preview | Temas/acento completos; KUI pendiente |
| Ktransfer | https://github.com/KoalaSan/Ktransfer/releases/tag/v0.1.0-alpha.4 | Flutter analyze + 146 tests; KUI parcial |
| KPDF Studio | https://github.com/KoalaSan/kpdf-studio/releases/tag/kpdf-studio-0.1.0-beta.9-debug | Beta existente; reconstrucción bloqueada por toolchain |
| Enforma | https://github.com/KoalaSan/enforma/releases/tag/v3.4 | Rama remota compila 3.4.1 con AGP 8.7.3/Gradle 8.10.2; publicación 3.4.1 bloqueada por firma |

## Bloqueos reales

- **Kgallery**: falta Flutter SDK para `analyze`/build; sin release.
- **KPDF Studio**: falta Flutter, NDK 29, JDK 21 y cargo-ndk para reconstruir; beta.9 sigue vigente.
- **Enforma 3.4.1**: compila, pero la clave de firma de v3.4 no está disponible; no se publicó con otra clave para romper la actualización.
- **Kmed**: snapshot incompleto (21 archivos de origen); no se publicó. Conservado localmente en commit `1fa30b0`.
- **Knotes WIP**: refactor experimental con cambio de `applicationId`; conservado localmente en `codex/knotes` (`8d96c55`) y no publicado para no romper datos.
- **Kalarm/Ktransfer**: temas/selector existen; integración del adaptador KUI v0.2.0 queda pendiente.

## Pruebas manuales

La verificación en dispositivo corresponde al usuario. No se ejecutaron ADB ni emuladores para pruebas manuales. Ningún APK es publicación de Google Play.