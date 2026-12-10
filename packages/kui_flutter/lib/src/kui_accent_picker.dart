import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'settings/kui_settings_models.dart';

/// Resultado de [showKuiAccentPicker].
@immutable
class KuiAccentSelection {
  const KuiAccentSelection({
    required this.mode,
    this.color,
    this.favorites = const <Color>[],
    this.recent = const <Color>[],
  });

  final KuiAccentMode mode;
  final Color? color;
  final List<Color> favorites;
  final List<Color> recent;
}

/// Selector de acento completo: rueda HSV, HEX validado, favoritos, recientes,
/// Material You, vista previa y restablecimiento. Emite el resultado al
/// aceptar; el estado en vivo se usa para la vista previa interna.
Future<KuiAccentSelection?> showKuiAccentPicker(
  BuildContext context, {
  required KuiAccentMode initialMode,
  Color? initialColor,
  List<Color> favorites = const <Color>[],
  List<Color> recent = const <Color>[],
  ColorScheme? dynamicScheme,
}) {
  return showDialog<KuiAccentSelection>(
    context: context,
    builder: (_) => KuiAccentPicker(
      initialMode: initialMode,
      initialColor: initialColor,
      favorites: favorites,
      recent: recent,
      dynamicScheme: dynamicScheme,
    ),
  );
}

class KuiAccentPicker extends StatefulWidget {
  const KuiAccentPicker({
    super.key,
    required this.initialMode,
    this.initialColor,
    this.favorites = const <Color>[],
    this.recent = const <Color>[],
    this.dynamicScheme,
  });

  final KuiAccentMode initialMode;
  final Color? initialColor;
  final List<Color> favorites;
  final List<Color> recent;
  final ColorScheme? dynamicScheme;

  @override
  State<KuiAccentPicker> createState() => _KuiAccentPickerState();
}

class _KuiAccentPickerState extends State<KuiAccentPicker> {
  late KuiAccentMode _mode = widget.initialMode;
  late Color? _color = widget.initialColor;
  late List<Color> _favorites = List<Color>.of(widget.favorites);
  late List<Color> _recent = List<Color>.of(widget.recent);
  late final TextEditingController _hex =
      TextEditingController(text: kuiColorToHex(_color ?? widget.initialColor ?? const Color(0xFF315C55)));
  final GlobalKey _wheelKey = GlobalKey();
  String? _hexError;

  Color get _effectiveColor {
    if (_mode == KuiAccentMode.materialYou) {
      return widget.dynamicScheme?.primary ?? _color ?? const Color(0xFF315C55);
    }
    return _color ?? widget.dynamicScheme?.primary ?? const Color(0xFF315C55);
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _setColor(Color color) {
    setState(() {
      _mode = KuiAccentMode.manual;
      _color = color;
      _hex.text = kuiColorToHex(color);
      _hexError = null;
    });
  }

  void _useMaterialYou() {
    if (widget.dynamicScheme == null) return;
    setState(() {
      _mode = KuiAccentMode.materialYou;
      _hex.text = kuiColorToHex(widget.dynamicScheme!.primary);
      _hexError = null;
    });
  }

  void _reset() {
    setState(() {
      _mode = KuiAccentMode.theme;
      _color = null;
      _hex.text = kuiColorToHex(widget.initialColor ?? const Color(0xFF315C55));
      _hexError = null;
    });
  }

  void _applyHex(String value) {
    final color = kuiParseHex(value);
    if (color == null) {
      setState(() => _hexError = 'Usa #RRGGBB o #AARRGGBB.');
      return;
    }
    _setColor(color);
  }

  void _addFavorite() {
    final color = _effectiveColor;
    if (_favorites.contains(color)) return;
    setState(() {
      _favorites.insert(0, color);
      if (_favorites.length > 12) _favorites.removeRange(12, _favorites.length);
    });
  }

  void _addRecent() {
    final color = _effectiveColor;
    setState(() {
      _recent.removeWhere((item) => item == color);
      _recent.insert(0, color);
      if (_recent.length > 12) _recent.removeRange(12, _recent.length);
    });
  }

  void _removeFavorite(Color color) {
    setState(() => _favorites.remove(color));
  }

  void _removeRecent(Color color) {
    setState(() => _recent.remove(color));
  }

  @override
  Widget build(BuildContext context) {
    final color = _effectiveColor;
    final onColor = color.computeLuminance() > 0.179 ? Colors.black : Colors.white;
    return AlertDialog(
      title: const Text('Color de acento'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 96,
                  color: color,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${kuiColorToHex(color)}\n${_mode.label}',
                          style: TextStyle(
                            color: onColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_mode == KuiAccentMode.materialYou)
                        Icon(Icons.auto_awesome, color: onColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Vista previa', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _AccentPreview(color: color),
              const SizedBox(height: 12),
              Text('Rueda cromática', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Center(
                child: GestureDetector(
                  onTapUp: (details) => _pickFromGlobal(details.localPosition),
                  onPanUpdate: (details) => _pickFromGlobal(details.localPosition),
                  child: CustomPaint(
                                    key: _wheelKey,
                                    size: const Size(230, 230),
                                    painter: _AccentWheelPainter(color: color),
                                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _hex,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  labelText: 'HEX',
                  hintText: '#315C55',
                  errorText: _hexError,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: _applyHex,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => _applyHex(_hex.text),
                  child: const Text('Aplicar HEX'),
                ),
              ),
              const SizedBox(height: 12),
              _ColorList(
                title: 'Favoritos',
                colors: _favorites,
                onPick: _setColor,
                onAdd: _addFavorite,
                onRemove: _removeFavorite,
                empty: 'Sin favoritos.',
              ),
              const SizedBox(height: 8),
              _ColorList(
                title: 'Recientes',
                colors: _recent,
                onPick: _setColor,
                onAdd: _addRecent,
                onRemove: _removeRecent,
                empty: 'Aún no hay recientes.',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _useMaterialYou,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Material You'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('Del tema'),
                  ),
                ],
              ),
              if (widget.dynamicScheme == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Material You requiere un esquema dinámico de la app.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            _addRecent();
            Navigator.of(context).pop(
              KuiAccentSelection(
                mode: _mode,
                color: _mode == KuiAccentMode.manual ? _color : null,
                favorites: _favorites,
                recent: _recent,
              ),
            );
          },
          child: const Text('Aplicar'),
        ),
      ],
    );
  }

  void _pickFromGlobal(Offset local) {
    final wheelContext = _wheelKey.currentContext;
    if (wheelContext == null) return;
    final box = wheelContext.findRenderObject() as RenderBox?;
    if (box == null) return;
    final global = box.localToGlobal(local);
    final center = box.size.center(Offset.zero);
    final delta = global - center;
    final radius = math.min(box.size.width, box.size.height) / 2;
    if (radius == 0) return;
    final hue = (math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360;
    final saturation = (math.sqrt(delta.dx * delta.dx + delta.dy * delta.dy) / radius)
        .clamp(0.0, 1.0);
    _setColor(HSVColor.fromAHSV(1, hue, saturation, 1).toColor());
  }
}

class _AccentPreview extends StatelessWidget {
  const _AccentPreview({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () {},
                child: const Text('Botón primario'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonal(
                onPressed: () {},
                child: const Text('Tonal'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Campo'))),
            const SizedBox(width: 8),
            Icon(Icons.check_circle, color: scheme.primary),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: color.withAlpha(0x33),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.star, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tarjeta de vista previa',
                    style: TextStyle(color: color.computeLuminance() > 0.179 ? Colors.black : Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorList extends StatelessWidget {
  const _ColorList({
    required this.title,
    required this.colors,
    required this.onPick,
    required this.onAdd,
    required this.onRemove,
    required this.empty,
  });

  final String title;
  final List<Color> colors;
  final ValueChanged<Color> onPick;
  final VoidCallback onAdd;
  final ValueChanged<Color> onRemove;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
            TextButton(onPressed: onAdd, child: const Text('Añadir actual')),
          ],
        ),
        if (colors.isEmpty)
          Text(empty, style: Theme.of(context).textTheme.bodyMedium)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final color in colors)
                GestureDetector(
                  onTap: () => onPick(color),
                  onLongPress: () => onRemove(color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _AccentWheelPainter extends CustomPainter {
  _AccentWheelPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    for (var i = 0; i < 360; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * 2 * math.pi / 360,
        2 * math.pi / 360,
        false,
        Paint()..color = HSVColor.fromAHSV(1, i.toDouble(), 1, 1).toColor(),
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = Colors.white.withAlpha(0x55));
    final hsv = HSVColor.fromColor(color);
    final point = center + Offset(
      math.cos(hsv.hue * math.pi / 180),
      math.sin(hsv.hue * math.pi / 180),
    ) * radius * hsv.saturation;
    canvas.drawCircle(point, 7, Paint()..color = Colors.black);
    canvas.drawCircle(point, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_AccentWheelPainter old) => old.color != color;
}