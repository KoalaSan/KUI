# Matriz de cumplimiento — Ecosistema K

Fecha: 2026-12-09. Criterio: un requisito cuenta como cumplido solo con evidencia de build/test/release o documento explícito. Las pruebas manuales en dispositivo son del usuario; no se usan ADB ni emuladores para esa verificación.

## Resumen

| App | Tres temas | Selector de acento | KUI | Build/test | Release | Estado |
|---|---|---|---|---|---|---|
| Knotes | sí | sí (estilo/tema/color) | adaptador v0.2.0 en geometría | `assembleFdroidDebug` + test | v0.1.1 | Integrado y publicado |
| Kloset | sí | sí (HEX/rueda/Material You) | adaptador v0.2.0 + prueba | `assembleDebug` + 96 tests | v0.1.0-alpha.3 | Integrado y publicado |
| Krutinas | sí | sí (HSV/HEX/favoritos/recientes/Material You) | perfiles KUI | `test` + `lintDebug` + `assembleDebug`; 27 tests | v2.0.0-dev.8 | Integrado y publicado |
| Kdiary | sí | sí (KUI sobre MaterialKolor) | perfiles KUI | evidencia previa 233 tests/lint | v2.2.2-clean | Verificado, sin cambios |
| Kalarm | sí | sí (HEX persistente) | pendiente | evidencia previa 1.167 tests/lint | v0.1.0-preview | Temas completos; KUI pendiente |
| Ktransfer | sí | sí (estilo/color) | parcial | `flutter analyze` + 146 tests | v0.1.0-alpha.4 | Publicado; KUI pendiente |
| Kgallery | parcial | planificado | planificado | no compilado (sin Flutter SDK) | sin release | Bloqueado |
| KPDF Studio | parcial | dinámico/claro/oscuro | pendiente | no recompilado (sin Flutter/NDK29/JDK21/cargo-ndk) | beta.9 | Bloqueado para reconstrucción |
| Enforma | parcial | sí (temas de acento) | pendiente | remoto compila con AGP 8.7.3/Gradle 8.10.2 | v3.4; 3.4.1 sin publicar | Compilado; release bloqueado por firma |
| Kmed | no verificable | declarado | no aplicado | snapshot incompleto (21 archivos de origen) | sin release | Bloqueado |

## Detalle y siguiente paso

### Knotes — v0.1.1
- Conserva `com.opennotes`, firma debug persistente y actualización desde v0.1.0.
- KUI v0.2.0 aporta `KuiMetrics`/`kuiShapes` a los tres temas; sin dependencia runtime nueva.
- Build OK, 1 suite unitaria sin fallos. Release con APK y SHA-256.
- Falta: prueba manual del usuario; ampliar cobertura de tests de tema/acento.

### Kloset — v0.1.0-alpha.3
- Conserva `app.kloset.wardrobe` y firma debug; 96 tests unitarios sin fallos.
- KUI v0.2.0 en geometría y prueba de radios/movimiento.
- Falta: pendientes ya listados en su `PROGRESS.md` (armario, estudio, estilista, lavandería, widgets, privacidad, validación visual).

### Krutinas — v2.0.0-dev.8
- Tres perfiles KUI, acento independiente, modo, HSV/HEX, favoritos/recientes, Material You, preview y herencia en widgets.
- 27 tests JVM, lint sin errores, build correcto. Release dev.8.
- Falta: prueba manual del usuario; revisar las labels pendientes de `ROADMAP.md`.

### Kdiary — v2.2.2-clean
- KUI sobre el motor MaterialKolor heredado; perfiles y acento independientes.
- Build/test/lint previos verificados por Codex; se evitó repetir la auditoría.
- Falta: validación en dispositivo por el usuario.

### Kalarm — v0.1.0-preview
- Tres temas y acento HEX persistentes; motor WakeNudge conservado.
- KUI v0.2.0 no integrado todavía; la migración de paquetes/iconos sigue pendiente.
- Siguiente: añadir `KuiMetrics` en `Shapes.kt`, build/test y release preview.1.

### Ktransfer — v0.1.0-alpha.4
- Selector de estilo en Flutter y APK arm64 firmado con clave de pruebas.
- KUI solo tiene el adaptador Dart de referencia; falta usarlo en `Theme`/botones.
- Siguiente: integrar métricas KUI, `flutter analyze`/test y release alpha.5.

### Kgallery — sin release
- Repositorio de planificación/base Flutter; el wrapper no pudo inicializar el SDK.
- Bloqueo: falta Flutter SDK para `analyze`/`build`. No se inventó compilación.

### KPDF Studio — beta.9
- Rediseño Material 3/expressive y beta.9 publicada.
- Bloqueo para reconstruir: falta Flutter, NDK 29, JDK 21 y cargo-ndk en este entorno.
- Siguiente: provir toolchain y reconstruir; no se modificó código.

### Enforma — v3.4 / 3.4.1
- Rama remota `main` está en 3.4.1 y compila con AGP 8.7.3/Gradle 8.10.2 (build OK, sin tests unitarios).
- Publicación de 3.4.1 bloqueada: la clave de firma de v3.4 no está en el entorno y se rechaza usar otra clave para un APK que debería actualizar in situ.
- Siguiente: recuperar la clave autorizada o decidir explícitamente una instalación fresca.

### Kmed — snapshot incompleto
- El repo tiene 21 archivos de origen de MedTimer y documentación de temas, pero no el código completo para validar tres temas ni release.
- Bloqueo: completar el snapshot o reemplazarlo por una copia funcional; no se publicó.

## Legenda

- **Integrado**: hay adaptador KUI o perfiles equivalentes y build/test real.
- **Verificado**: evidencia previa suficiente y sin cambios pendientes.
- **Pendiente**: trabajo no terminado, no un fallo silencioso.
- **Bloqueado**: falta toolchain, firma, acceso o código; se registró y se continuó con lo demás.