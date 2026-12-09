# Identidad y lanzador KUI

## Regla única

Cada aplicación de la familia K usa una silueta de `assets/icons` y un nombre de
instalación explícito. No se copian logotipos upstream ni se reutilizan símbolos
de otra app. El fondo es opcional y puede teñirse con el color de marca; la
silueta y su versión monocromática no cambian.

## Siluetas

| App | Silueta | Archivo |
| --- | --- | --- |
| Kalarm | campana | `kalarm.svg` |
| Kdiary | cuaderno/moon | `kdiary.svg` |
| Kgallery | foto/enmarcado | `kgallery.svg` |
| Kloset | percha | `kloset.svg` |
| Kmed | cruz médica | `kmed.svg` |
| Knotes | página/nota | `knotes.svg` |
| Krutinas | espiral | `krutinas.svg` |
| Ktransfer | intercambio de flechas | `ktransfer.svg` |

Cada SVG lleva `data-kui-shape` y canvas 512×512. Para adaptar un icono
adaptativo, conserva la silueta y crea `foreground` y `monochrome`; el fondo
puede ser un color propio.

## Contrato por app

`branding/apps.json` declara el manifiesto, el nombre esperado y, cuando aplica,
el marcador KUI en los drawables del lanzador. El marcador es un comentario
`kui:<app>` para que la validación detecte iconos copiados de otra app o
generados ad hoc.

## Comandos

```bash
# Validar la hoja de iconos (8 siluetas, metadatos y canvas)
python3 tools/check_kui_icons.py

# Validar nombres y recursos adaptativos de las apps del ecosistema
python3 tools/validate_branding.py
```

La segunda espera `branding/apps.json` con `root` apuntando al directorio que
contiene los repositorios. Añade una app solo después de comprobar su
`AndroidManifest.xml`, su `app_name`/`brand_app_name` y sus drawable adaptativos.

## Integración en CI

- `check_kui_icons.py` se ejecuta en cada push/PR de KUI.
- `validate_branding.py` se ejecuta en el CI del monorepo o en una matriz con los
  repositorios montados; falla si un nombre cambia, falta un adaptativo o un
  drawable marcado deja de llevar el marcador KUI.
