# Catálogo y matriz de integración

Estado al 2026-12-10. "Compilado" significa que se ejecutó una tarea real de Gradle/Flutter y se conservó el artefacto o su evidencia. "Pendiente" no es una sospecha: es un bloqueo o trabajo no terminado registrado en el repositorio.

| App | Repo independiente | Tecnología | Tres temas | Integración KUI | Release |
|---|---|---|---|---|---|
| KUI | sí | Tokens/Kotlin/Flutter/Views | sí | sistema base + ajustes 0.3.0 + card theme compatible 3.41 | v0.3.0 |
| Knotes | sí | Kotlin/Compose | sí | adaptador KUI v0.2.0 en geometría | v0.1.1 / 0.1.3 |
| Kloset | sí | Kotlin/Compose | sí | adaptador KUI v0.2.0 en geometría + prueba | v0.1.0-alpha.4 |
| Krutinas | sí | Kotlin/Compose | sí | perfiles KUI en código de app | v2.0.0-dev.9 |
| Kdiary | sí | Kotlin/Compose | sí | perfiles KUI sobre MaterialKolor | v2.2.2-kdiary.4.1 debug universal |
| Kalarm | sí | Kotlin/Compose | sí | temas propios; adaptador KUI pendiente | v0.1.0-preview |
| Ktransfer | sí | Flutter/Rust | sí | selector de estilo propio + KUI 3.41 | v1.19.1+655 / v0.1.0-alpha.6 |
| Kgallery | sí | Flutter | parcial | planificación, sin compilación | v0.1.1-debug |
| KPDF Studio | sí | Rust/Flutter/Android | parcial | rediseño Material 3; integración KUI pendiente | beta.9 |
| Enforma | sí | Kotlin/Compose | sí | tema propio; integración KUI pendiente | v3.4 |

## Lectura de la matriz

- **Knotes/Kloset/Krutinas/Kdiary**: tienen los tres estilos y, en los tres primeros, el adaptador v0.2.0 o perfiles KUI verificados con build/test. Kdiary ya estaba compilado/publicado; no se repitió su auditoría.
- **Kalarm**: temas y acento completos según su PROGRESS, pero no usa el adaptador KUI v0.2.0; es el siguiente integración natural.
- **Ktransfer**: selector de estilo en Flutter y release publicado; falta alinear geometría/movimiento con KUI.
- **Kgallery**: repositorio de planificación/base Flutter; falta Flutter SDK para `analyze`/`build`.
- **KPDF Studio**: repositorio Rust/Flutter con beta.9; falta toolchain (Flutter, NDK 29, JDK 21, cargo-ndk) para reconstruir.
- **Enforma**: app Kotlin con release 3.4; el árbol local pide Gradle 9.1 y el wrapper es 8.9, por lo que no se recompiló 3.4.1.

Los APK publicados son de depuración o de clave de pruebas, salvo indicación; no son firmas de producción ni publicaciones de Google Play. La prueba manual en dispositivo corresponde al usuario.

## Correcciones críticas 2026-12-10

- **Kdiary 2.2.2-kdiary.4.1**: dos APK universales con todas las arquitecturas (`arm64-v8a`, `armeabi-v7a`, `x86`, `x86_64`) y versionCode 202025. Uno con paquete `com.kdiary.app.debug` y otro con paquete de release `com.kdiary.app` (debug key), para resolver el fallo de instalación por ABI/package. Nuevo ícono KUI de cuaderno.
- **Kgallery 0.1.1-debug**: fondo adaptativo cambiado de blanco a `#7A2C91` para que la silueta blanca sea visible; versionCode 2.
- **Ktransfer 1.19.1+655**: ícono de intercambio KUI (fondo blanco, morado) y corrección de compatibilidad KUI/Flutter 3.41 (`CardTheme` → esquema sin `cardTheme` para evitar el error de compilación). Firma idéntica a la release anterior.
- **KUI**: corrección de `kui_theme.dart` para Flutter 3.41; hoja de iconos actualizada con las diez apps; sistema universal de ajustes 0.3.0 con catálogo, perfiles por app, almacenamiento, respaldo/importación/exportación y pruebas.

Enlace directo de los APK vigentes: [Kdiary](https://github.com/KoalaSan/kdiary/releases/tag/kdiary-v2.2.2-kdiary.4.1-debug-universal) · [Kgallery](https://github.com/KoalaSan/KGALLERY/releases/tag/v0.1.1-debug) · [Ktransfer](https://github.com/KoalaSan/Ktransfer/releases/tag/v0.1.0-alpha.6).

Validación pendiente: arranque real en dispositivo de Kdiary/Kgallery/Ktransfer (no se usa ADB/emulador), pruebas de Knotes/Kmed/KPDF/Kalarm/Enforma cuando terminen sus builds y la matriz final de ajustes KUI 0.3.0.