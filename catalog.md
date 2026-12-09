# Catálogo y matriz de integración

Estado al 2026-12-09. "Compilado" significa que se ejecutó una tarea real de Gradle/Flutter y se conservó el artefacto o su evidencia. "Pendiente" no es una sospecha: es un bloqueo o trabajo no terminado registrado en el repositorio.

| App | Repo independiente | Tecnología | Tres temas | Integración KUI | Release |
|---|---|---|---|---|---|
| KUI | sí | Tokens/Kotlin/Flutter/Views | sí | sistema base | v0.2.0 (esta entrega) |
| Knotes | sí | Kotlin/Compose | sí | adaptador KUI v0.2.0 en geometría | v0.1.1 |
| Kloset | sí | Kotlin/Compose | sí | adaptador KUI v0.2.0 en geometría + prueba | v0.1.0-alpha.3 |
| Krutinas | sí | Kotlin/Compose | sí | perfiles KUI en código de app | v2.0.0-dev.8 |
| Kdiary | sí | Kotlin/Compose | sí | perfiles KUI sobre MaterialKolor | v2.2.2-clean |
| Kalarm | sí | Kotlin/Compose | sí | temas propios; adaptador KUI pendiente | v0.1.0-preview |
| Ktransfer | sí | Flutter/Rust | sí | selector de estilo propio | v0.1.0-alpha.4 |
| Kgallery | sí | Flutter | parcial | planificación, sin compilación | sin release |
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