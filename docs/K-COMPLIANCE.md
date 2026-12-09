# K-COMPLIANCE · estándar central para Google Play

Versión: 1.0 · 2026-12-09
Alcance: todas las apps del ecosistema K (Kalarm, Kdiary, Ktransfer, Kgallery, KPDF Studio, EnForma, Knotes, Krutinas, Kloset, Kmed).

Este documento es la lista de verificación común. No sustituye las reglas de Google Play ni las políticas de cada app. Antes de subir a Play, la app debe cumplir la versión vigente de cada requisito y la ficha de Play Console.

## 1. Requisitos oficiales vigentes (consultar antes de cada envío)

- **Nivel de API de destino:** Google Play exige que las apps nuevas y las actualizaciones apunten a un nivel de API reciente. Revisa la fecha vigente en la ayuda oficial y no copies esta tabla sin comprobarla.
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/9858077>
- **App Bundle / AAB:** las entregas a Play se publican como Android App Bundle (o App Bundle instantáneo), no como APK único; los APK se usan para pruebas/otros canales.
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/10221508>
- **Firma de la app:** Play App Signing o firma propia según el caso; la clave de subida y la de aplicación se gestionan en Play Console o en el almacén de claves. No comitas keystores ni contraseñas.
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/1329723>
- **Seguridad de la app y datos:** cumple las políticas de seguridad, privacidad y datos personales; declara los datos y seguridad en Data Safety.
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/6375727>
- **Política de privacidad:** URL pública y accesible; coherente con lo recogido y con la política de la app.
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/10221508> (ver también la sección de privacidad de Play Console)
- **Permisos:** solo los necesarios para la funcionalidad declarada; justifica los sensibles y respeta las reglas de Android 13+ (notificaciones, ubicación, cámara, micrófono, etc.).
  - Ayuda: <https://support.google.com/googleplay/android-developer/answer/6201977>
- **Funcionalidad mínima:** la app debe funcionar como se describe en la ficha; no hábeos, contenido engañoso ni funcionalidad inaccesible.
- **Accesibilidad:** etiquetas, contraste, tamaños de fuente, orden de foco y soporte TalkBack; las apps con pantallas complejas deben probar accesibilidad.
- **Calificación de contenido:** completar el cuestionario y cumplir las políticas de contenido.
- **Anuncios/IAP:** si no hay anuncios ni compras, declararlo; si los hay, cumplir sus políticas y las de Google Play.
- **Pruebas:** APK/AAB de compilación, pruebas automatizadas, lint/ANR/seguridad cuando aplique y prueba manual en dispositivo. El usuario realiza las pruebas físicas; no se usan ADB/emuladores para pruebas manuales.

## 2. Contrato de versión y firma

- `versionCode` crece en cada publicación; `versionName` legible y coherente con CHANGELOG.
- El APK/AAB se firma con la misma clave del repositorio publicado. Si no hay clave, se documenta el bloqueo y no se sustituye la firma original.
- No se rompe la compatibilidad de actualización: mismo `applicationId`, mismo esquema de datos y migraciones verificadas.
- Los cambios de paquete o firma no se publican como actualización; se documentan como instalación paralela.

## 3. Verificación por app

| App | Stack | Versión/Code | Target SDK | Firma conocida | Estado |
|---|---|---|---|---|---|
| Kalarm | Kotlin/Compose | v0.1.0-preview | 35 (verificar) | debug/preview | Build + tests OK; KUI integrado |
| Kdiary | Kotlin/Compose | 2.2.2-kdiary.4 | 36 | FOSS/test | Build OK; KUI integrado |
| EnForma | Kotlin/Compose | 3.5.0 / 18 | 35 | sin keystore en repo | Build OK; KUI integrado |
| KPDF Studio | Kotlin/Rust | 0.1.0-beta.9 / 10009 | 36 | clave de env/debug | Build debug arm64 OK; KUI integrado |
| Ktransfer | Flutter/Rust | 1.19.0 / 65 | verificar | debug | KUI picker integrado; build bloqueado por plugin Gradle 25.0.3 |
| Kgallery | Flutter/Dart | verificar | verificar | debug | KUI picker integrado; pub get bloqueado por dependencia git inexistente |
| Knotes | Kotlin/Compose | 0.1.1 / 17 | verificar | publicado | Build/publicado previo |
| Krutinas | Kotlin | 2.0.0-dev.8 | verificar | verificar | Build previo |
| Kloset | Kotlin | 0.1.0-alpha.3 / 3 | verificar | verificar | Build previo |
| Kmed | Kotlin/MedTimer snapshot | snapshot | verificar | no publicada | Bloqueo: origen autorizado no localizado |

## 4. Comandos de verificación

```bash
# Kalarm (Kotlin)
./gradlew :app:assembleDebug
./gradlew :app:testDebugUnitTest

# Kdiary (Kotlin)
./gradlew :app:assembleDebug
./gradlew :app:testDebugUnitTest

# EnForma (Kotlin)
./gradlew :app:assembleDebug

# KPDF Studio (Kotlin/Rust, arm64)
cd apps/pdfcraft-android/android
./gradlew :app:assembleDebug -Ppdfcraft.abis=arm64-v8a

# KUI Flutter
cd packages/kui_flutter
flutter test
```

Los resultados deben guardarse con la fecha, commit, versión, ruta del artefacto y tamaño. No se afirman pruebas que no se ejecutaron.

## 5. Bloqueos conocidos

- **EnForma:** no hay keystore de release en el repositorio; la firma original no se puede recuperar sin credenciales o el material de firma. Se continúa con debug/preview y se documenta.
- **Kmed:** no se localizó un repositorio autorizado `KoalaSan/Kmed` en GitHub; el snapshot local es `1fa30b0` (MedTimer base + staging). No se publica ni se se inicializa un repo nuevo sin autorización.
- **Ktransfer:** selector KUI integrado y `flutter pub get`/analyze OK; `flutter build` bloqueado por `dev.flutter.flutter-plugin-loader` 25.0.3 con Flutter 3.41.9/Gradle 8.14.7.
- **Kgallery:** selector KUI integrado; `flutter pub get` bloqueado por la dependencia git `deckerst/flutter_google_charts` (repositorio no encontrado).

## 6. Reglas de privacidad y datos

- Sin datos sanitarios reales en fixtures, logs o IA.
- Offline por defecto, sin publicidad ni suscripción salvo que la app lo declare.
- Las copias del sistema y las conexiones externas se desactivan por defecto cuando la app lo soporte.
- Las credenciales y keystores no se versionan; se usan variables de entorno o almacenes seguros.


## Branding y lanzador (comprobación automatizada)

- `tools/check_kui_icons.py` verifica las ocho siluetas, `data-kui-shape`, canvas
  512×512 y rect de fondo.
- `tools/validate_branding.py` verifica nombre de instalación, adaptativo,
  foreground/monochrome y marcadores `kui:<app>` usando `branding/apps.json`.
- El CI de KUI ejecuta la primera comprobación; el CI del ecosistema ejecuta la
  segunda con los repositorios montados. Un fallo bloquea la publicación.
