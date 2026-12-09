# Temas

El tema cambia forma, densidad, tipografía, iconografía, movimiento y composición. El acento seleccionado por el usuario se aplica después del estilo, manteniendo contraste calculado y estados de foco visibles.

| Estilo | Radio / trazo / movimiento | Composición | Tipografía |
|---|---|---|---|
| Minimalista | 12dp / 1dp / 1.0 | tarjetas sobrias, espacios amplios, navegación estable | sistema |
| E-girl | 8dp / 2dp / 1.0 | contornos marcados, chips angulares, detalles de brillo no esenciales | monoespaciada |
| Kawaii | 24dp / 1dp / 0.85 | superficies suaves, tarjetas redondeadas, composición apilada | redondeada |

Cada estilo conserva la misma función y semántica. El modo claro/oscuro/sistema y el selector de acento son independientes del estilo.

## Selector de apariencia

La consigna es una pantalla de ajustes autónoma, no un cambio de color a ciegas:

- **Estilo**: Minimalista, E-girl y Kawaii, con efecto real en formas, espacios, tipografía, tarjetas, navegación, animaciones y widgets.
- **Acento**: HEX `#RRGGBB`, rueda HSV, favoritos, recientes, Material You (API 31+), vista previa en vivo y restablecimiento.
- **Modo**: claro, oscuro y sistema, persistente e independiente del estilo.
- **Vista previa**: muestras de botón, tarjeta, campo, fila de ajustes y estado vacío/error antes de guardar.
- **Accesibilidad**: contraste WCAG AA para texto normal, objetivos de 48dp, estado de foco, no usar color como único señal, escala de fuente, RTL y `reduceMotion`.
- **Persistencia**: estilo, modo y acento se guardan por separado; los widgets heredan la apariencia sin exponer datos privados.

## Implementación

Compose: `adapters/compose/KuiTheme.kt` expone `KuiTheme`, `kuiColorScheme`, `kuiMetrics`, `kuiShapes` y `KuiMotion`. La vista previa y el selector están en `KuiComponents.kt` y `KuiColorPicker.kt`.

Flutter: `adapters/flutter/kui_tokens.dart` conserva las métricas y el touch target; la app puede mapearlos a `ThemeData`/chip y al selector nativo.

Views: `adapters/android-views/kui_attrs.xml` declara el atributo de estilo y el touch target; la app resuelve colores y formas desde tokens.

Las tres plataformas deben conservar la misma semántica: el estilo cambia forma y composición, el acento cambia color, y el modo cambia superficie/texto.