# KUI

Sistema de diseño compartido del ecosistema K. KUI mantiene tokens, contratos de componentes, identidad visual y adaptadores ligeros para Jetpack Compose, Flutter y Android Views.

## Alcance

- Minimalista (predeterminado), E-girl y Kawaii, cada uno con variantes clara y oscura.
- Color independiente del estilo: HEX, semilla Material You, recientes, favoritos y modo de contraste.
- Tokens semánticos para superficie, contenido, borde, foco, estado, forma, espacio y movimiento.
- Iconos originales diferenciables para Kalarm, Knotes, Ktransfer, Kdiary, Kloset, Kgallery, Kmed y Krutinas.
- Adaptadores sin dependencia obligatoria entre aplicaciones.

KUI no contiene datos de usuario, cuentas, telemetría ni servicios de pago.

## Uso

Lee [START_HERE.md](START_HERE.md), importa únicamente el adaptador de la tecnología del proyecto y conserva el `applicationId`, la firma y las migraciones existentes. Consulta [docs/COMPONENTS.md](docs/COMPONENTS.md) y [docs/THEMES.md](docs/THEMES.md) antes de extraer código de una app.

## Compilable Compose (0.2.0)

`adapters/compose/KuiTheme.kt` aporta `KuiTheme`, `kuiColorScheme`, `kuiMetrics`, `kuiShapes` y `KuiMotion`. `KuiComponents.kt` incluye tarjetas, filas de ajustes, estados vacíos/errores/loading y selectores de estilo/modo. `KuiColorPicker.kt` implementa HEX validado, rueda HSV, favoritos, recientes, Material You, vista previa y reset.

Ver `docs/THEMES.md`, `docs/COMPONENTS.md`, `catalog.md` y `icons-sheet.html`. Las plantillas de icono adaptativo están en `assets/android/`.

## Adaptadores

KUI v0.2.0 incluye un adaptador Compose compilable (AAR) y un paquete Flutter con pruebas. El mecanismo versionado y reproducible está en `docs/ADAPTERS.md`: las apps fijan un commit/tag y no copian componentes a mano.

## Licencias

Los tokens, documentación y recursos originales de este repositorio se distribuyen bajo Apache-2.0. Las aplicaciones consumidoras conservan sus licencias y avisos upstream.
