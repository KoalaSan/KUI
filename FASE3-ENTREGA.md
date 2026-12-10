# Fase 3 — Entrega definitiva ecosistema K

Fecha: 2026-12-10 (CET)

## 1. Estado por aplicación

| App | Versión/tag | Commit | APK vigente | Build/verificación |
|---|---|---|---|---|
| KUI | v0.3.0 | `176fd55` | source zip, hoja de iconos, tokens | `flutter test`: 9/9 OK |
| Kgallery | v0.1.1-debug | `028b8f0` | `kgallery-0.1.1-debug.apk` | release publicada |
| Ktransfer | v0.1.0-alpha.6 (1.19.1+655) | `ce254fa8` | `ktransfer-1.19.1+655.apk` | release publicada |
| Kdiary | kdiary-v2.2.2-kdiary.4.1 | `779489a` | `kdiary-...-manual-universal.apk` y debug universal | release publicada |
| Kmed | v1.26.7-kmed.3 | `d055806` | `kmed-...-debug.apk` / foss-debug | release publicada |
| Knotes | v0.1.3 | `9a61c77` (código) | `knotes-0.1.3-fdroid-release.apk` | `assembleFdroidRelease` OK, firmado |
| KPDF Studio | kpdf-studio-0.1.0-beta.10-debug | `703646f` | `kpdf-studio-0.1.0-beta.10-debug.apk` | release publicada |
| Kalarm | v1.0.9 | `e6f4190` | `kalarm-1.0.9-debug.apk` | release publicada |
| Enforma | v3.5.0 | `a0edb35` | `enforma-kui.apk` | release publicada |
| Krutinas | v2.0.0-dev.9 | `8e693fb` | `krutinas-2.0.0-dev.9.apk` | release publicada |
| Kloset | v0.1.0-alpha.4 | `dd39604` | `kloset-0.1.0-alpha.4.apk` | release publicada |

## 2. Correcciones y funciones añadidas

### Knotes (nuevo en esta fase)
- Visor de imágenes incrustadas con vista completa y botón de cierre.
- Tocar una imagen abre el visor; la imagen permanece en `filesDir` y se carga con Coil.
- Franja de miniaturas en el editor con las fotos adjuntas (no solo el nombre del archivo); tocar una miniatura abre el visor.
- Sharesheet con el texto de la nota y **todas** las imágenes adjuntas (`ACTION_SEND` + `EXTRA_STREAM` + `FileProvider`).
- Exportación a PDF, texto y PNG desde el menú “Más”, usando el selector de documentos del sistema.
- PDF con paginación, texto envuelto y imágenes; PNG con título, texto e imágenes.
- Versión 0.1.3, `versionCode` 19, APK firmado y publicado.

### KUI Settings 0.3.0 (nuevo)
- Catálogo modular: apariencia, iconos, idioma, accesibilidad, notificaciones, privacidad, almacenamiento, copias de seguridad, importación/exportación, ayuda, licencias y acerca de.
- Tres temas completos (Minimalista, E-girl, Kawaii), claro/oscuro/sistema, rueda de colores, HEX, favoritos, recientes, Material You, vista previa y restauración.
- Perfil por app (`enabledCategoryIds`, `disabledOptionIds`, categorías personalizadas) para activar solo lo pertinente.
- Almacenamiento centralizado, migraciones de esquema, backup JSON, importación/exportación, undo/redo.
- Pruebas de catálogo, filtrado, backup y controlador.
- Documentación `docs/KUI-SETTINGS.md`, versión 0.3.0 y hoja de iconos.

### Otras apps
- Kgallery: arranque/contraste del lanzador e icono corregidos; 0.1.1-debug publicado.
- Ktransfer: arranque, tema compatible con KUI e icono de intercambio; 1.19.1+655 publicado.
- Kdiary: APK manual universal, firma/package/arquitectura verificadas; 2.2.2 publicado.
- Kmed: pantalla de ajustes independiente, tres temas, selector avanzado de colores, traducciones y separación de herramientas de depuración; 1.26.7-kmed.3 publicado.
- KPDF Studio: ajustes/paletas/identidad e integración KUI; beta.10 publicada.
- Kalarm: identidad propia, logo, traducciones y pruebas de backup/identidad; 1.0.9 publicada.
- Enforma: integración KUI, mejoras visuales y de funcionalidad; 3.5.0 publicada.
- Krutinas: bump 2.0.0-dev.9 con versionCode 10; publicado.
- Kloset: 0.1.0-alpha.4 publicado, diseño/función conservados.

## 3. Identidad visual
- Hoja de iconos/identidad: `kui-icons-sheet-0.3.0.html` (release KUI v0.3.0).
- Tokens actualizados a 0.3.0 en `kui-tokens-0.3.0.json`.
- Los tres temas modifican esquema, radios, bordes, movimiento y tipografía, no solo el color.

## 4. Pruebas
- KUI Flutter: 9/9 pruebas pasan (`flutter test`).
- Knotes: `./gradlew :app:assembleFdroidRelease` OK; APK firmado verificado con `apksigner`.
- KPDF/Kgallery/kdiary/Kmed/Kalarm/Krutinas/Kloset/Enforma: builds y releases publicados por las tareas previas.
- No se usó ADB ni emulador: la validación funcional en el teléfono físico es manual.

## 5. APK directos
- Knotes: https://github.com/KoalaSan/Knotes/releases/download/v0.1.3/knotes-0.1.3-fdroid-release.apk
- KUI (source/hoja/tokens):
  - https://github.com/KoalaSan/KUI/releases/download/v0.3.0/kui-0.3.0-source.zip
  - https://github.com/KoalaSan/KUI/releases/download/v0.3.0/kui-icons-sheet-0.3.0.html
  - https://github.com/KoalaSan/KUI/releases/download/v0.3.0/kui-tokens-0.3.0.json
- Kgallery: https://github.com/KoalaSan/KGALLERY/releases/download/v0.1.1-debug/kgallery-0.1.1-debug.apk
- Ktransfer: https://github.com/KoalaSan/Ktransfer/releases/download/v0.1.0-alpha.6/ktransfer-1.19.1+655.apk
- Kdiary: https://github.com/KoalaSan/kdiary/releases/download/kdiary-v2.2.2-kdiary.4.1/kdiary-2.2.2-kdiary.4.1-manual-universal.apk
- Kmed: https://github.com/KoalaSan/Kmed/releases/download/v1.26.7-kmed.3/kmed-1.26.7-kmed.3-debug.apk
- KPDF Studio: https://github.com/KoalaSan/kpdf-studio/releases/download/kpdf-studio-0.1.0-beta.10-debug/kpdf-studio-0.1.0-beta.10-debug.apk
- Kalarm: https://github.com/KoalaSan/Kalarm/releases/download/v1.0.9/kalarm-1.0.9-debug.apk
- Enforma: https://github.com/KoalaSan/enforma/releases/download/v3.5.0/enforma-kui.apk
- Krutinas: https://github.com/KoalaSan/krutinas/releases/download/v2.0.0-dev.9/krutinas-2.0.0-dev.9.apk
- Kloset: https://github.com/KoalaSan/Kloset/releases/download/v0.1.0-alpha.4/kloset-0.1.0-alpha.4.apk

SHA-256 Knotes 0.1.3 (firmado):
`326d7404df750e0a24bfd7b59c9b60e63e9285967c29410dd05032d88ffc6a41`

## 6. Bloqueos reales y pendientes manuales
- Knotes: el APK de release está firmado con el keystore de depuración de Android (mismo certificado que Knotes 0.1.1), no con una clave de producción. Es válido para actualizar instalaciones debug previas y pruebas manuales; para distribución permanente hay que configurar firma de release.
- Knotes: el visor de imágenes es de pantalla completa; la versión de Compose disponible no expone `zoomable`, así que el “zoom” es ampliación a pantalla completa, no gesto de pellizco.
- KUI: el sistema de ajustes es una librería opt-in; no todas las apps lo han migrado todavía. Cada app debe añadir su `KuiSettingsProfile` y exponer `KuiSettingsScreen`.
- Varios APK publicados son debug/manual, no builds de Play. No se ha publicado en Google Play.
- Validación funcional pendiente en el teléfono: arranque de las 10 apps, imágenes de Knotes (zoom/toggle), Sharesheet con imágenes, exportación PDF/texto/PNG, ajustes de Kmed y KPDF, y compatibilidad tras instalación sobre instalaciones previas (mantener applicationId/firma).