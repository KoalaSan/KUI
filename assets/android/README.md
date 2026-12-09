# Recursos Android de icono

- `ic_launcher_foreground.xml`: marca K en la zona segura de un ícono adaptativo (108dp, símbolo dentro del círculo de 66dp).
- `ic_launcher_background.xml`: fondo verde KUI `#315C55`.
- `ic_launcher_monochrome.xml`: silueta para íconos monocromáticos/temáticos (Android 13+).

Ejemplo en `mipmap-anydpi-v26/ic_launcher.xml`:

```xml
<mipmap xmlns:android="http://schemas.android.com/apk/res/android"
    android:name="@drawable/ic_launcher">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</mipmap>
```

Las apps consumidoras mantienen su propio `applicationId`, firma y mapeo de icono; estos recursos son una plantilla KUI. Para íconos por app, usa la familia `assets/icons/*.svg` como fuente y preserva los diseños ya validados.