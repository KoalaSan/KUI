# Componentes

Contrato mínimo común: botón primario/secundario, tarjeta, campo de texto, selector, interruptor, calendario, navegación, diálogo, snackbar, loading, empty, error, ajustes de apariencia y widget.

Todos los controles interactivos usan como mínimo 48dp, tienen estado de foco y texto de apoyo, y no comunican estados únicamente por color. Respeta `reduceMotion`, escala de fuente y RTL.

## API Compose (KUI 0.2.0)

- `KuiTheme(style, dark, content, accent, dynamicColor, context)` / `KuiTheme(style, mode, content, ...)`: tema Material 3 con formas y esquema de KUI.
- `kuiColorScheme(style, dark, accent, dynamic, context)`: esquema semántico reutilizable.
- `kuiMetrics(style)`: radio, trazo y escala de movimiento.
- `kuiShapes(style)`: formas `small/medium/large` derivadas del radio.
- `KuiCard`, `KuiSettingsRow`, `KuiLoading`, `KuiEmptyState`, `KuiErrorState`.
- `KuiStyleSelector`, `KuiModeSelector`: selección de estilo y modo.
- `KuiColorPicker`: HEX, rueda HSV, recientes, favoritos, Material You, vista previa y reset.
- `KuiColorWheel`: rueda interactiva con arrastre.

Ejemplo:

```kotlin
KuiTheme(style = KuiStyle.EGIRL, mode = KuiMode.SYSTEM, accent = Color(0xFF7A2C91)) {
    KuiSettingsRow(
        title = "Tema visual",
        supportingText = "Cambia forma y composición",
        trailing = { KuiStyleSelector(...) },
    )
    KuiColorPicker(
        currentColor = accent,
        onColorChange = { accent = it },
        recentColors = recents,
        favoriteColors = favorites,
        dynamicColor = dynamic,
        onToggleMaterialYou = { dynamic = it },
        onReset = { accent = Color.Unspecified },
    )
}
```

`KuiColorPicker` emite un color solo cuando el HEX es válido (`#RRGGBB`); el campo muestra error si el valor es inválido. La rueda mapea ángulo a tono y radio a saturación con valor 1.

## Reglas

- Botón primario/secundario: superficie contendida, texto contrastado, 48dp mínimo y estado de foco.
- Campo de texto: relleno/opcional, etiqueta, texto de apoyo y error con icono/texto, no solo color.
- Tarjeta: forma KUI, separación interna 16dp y elevación solo cuando aporte jerarquía.
- Selector: una selección visible, etiqueta de estado y alternativa accesible (foco/teclado).
- Loading/empty/error: texto de estado y acción cuando proceda; el error no usa solo color.
- Diálogo/snackbar: controles alcanzables y mensajes localizados.
- Widgets: heredan estilo/modo/acento, usan colores con contraste y no requieren pantalla para funciones críticas.

## Flutter y Views

- Flutter: mapear `kuiMetrics` a `borderRadius`/`Stroke` y `ThemeData`; el selector puede usar `ColorScheme` + un wheel propio.
- Views: usar `kui_attrs.xml` para el estilo y `48dp`; resolver colores/radios desde `kui.tokens.json` o un resource table generada.
- En todas las plataformas, el acento se valida y se persiste junto con estilo y modo; Material You solo cuando el SO/plataforma lo soporta.