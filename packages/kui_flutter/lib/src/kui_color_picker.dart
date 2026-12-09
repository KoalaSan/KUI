import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Selector de acento KUI: rueda HSV, HEX, favoritos, recientes, Material You
/// y vista previa. Emite el color mientras se edita.
class KuiColorPicker extends StatefulWidget {
  const KuiColorPicker({
    super.key,
    this.initialColor = const Color(0xFF315C55),
    this.favorites = const [],
    this.recent = const [],
    this.dynamicScheme,
    required this.onChanged,
  });

  final Color initialColor;
  final List<Color> favorites;
  final List<Color> recent;
  final ColorScheme? dynamicScheme;
  final ValueChanged<Color> onChanged;

  @override
  State<KuiColorPicker> createState() => _KuiColorPickerState();
}

class _KuiColorPickerState extends State<KuiColorPicker> {
  late Color _color = widget.initialColor;
  late final List<Color> _favorites = [...widget.favorites];
  late final List<Color> _recent = [...widget.recent];
  late final TextEditingController _hex = TextEditingController(text: _color.toHex());

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _set(Color color) {
    setState(() => _color = color);
    _hex.text = color.toHex();
    widget.onChanged(color);
  }

  void _addFavorite() {
    if (!_favorites.contains(_color)) {
      setState(() => _favorites.insert(0, _color));
      if (_favorites.length > 12) _favorites.removeRange(12, _favorites.length);
    }
  }

  void _addRecent() {
    _recent.removeWhere((c) => c == _color);
    _recent.insert(0, _color);
    if (_recent.length > 12) _recent.removeRange(12, _recent.length);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Color de acento'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  height: 72,
                  color: _color,
                  alignment: Alignment.center,
                  child: Text(
                    _color.toHex(),
                    style: TextStyle(
                      color: _onFor(_color),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Rueda cromática', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _WheelTab(color: _color, onChanged: _set),
              const SizedBox(height: 12),
              _HexTab(
                controller: _hex,
                onApplied: (value) {
                  final parsed = _parseHex(value);
                  if (parsed != null) _set(parsed);
                },
              ),
              const SizedBox(height: 12),
              _ColorsTab(
                title: 'Favoritos',
                colors: _favorites,
                onPick: _set,
                onAdd: _addFavorite,
                empty: 'Sin favoritos todavía.',
              ),
              const SizedBox(height: 12),
              _ColorsTab(
                title: 'Recientes',
                colors: _recent,
                onPick: _set,
                onAdd: _addRecent,
                empty: 'Aún no hay recientes.',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (widget.dynamicScheme != null)
                    TextButton.icon(
                      onPressed: () => _set(widget.dynamicScheme!.primary),
                      icon: const Icon(Icons.wb_twilight),
                      label: const Text('Material You'),
                    )
                  else
                    Expanded(
                      child: Text(
                        'Material You requiere el esquema dinámico de la app.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  const Spacer(),
                  TextButton(onPressed: _addFavorite, child: const Text('Favorito')),
                  TextButton(onPressed: _addRecent, child: const Text('Reciente')),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_color),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}

/// Muestra el selector y devuelve el color elegido, o null si se cancela.
Future<Color?> showKuiColorPicker(
  BuildContext context, {
  Color initialColor = const Color(0xFF315C55),
  List<Color> favorites = const [],
  List<Color> recent = const [],
  ColorScheme? dynamicScheme,
}) {
  return showDialog<Color>(
    context: context,
    builder: (_) => KuiColorPicker(
      initialColor: initialColor,
      favorites: favorites,
      recent: recent,
      dynamicScheme: dynamicScheme,
      onChanged: (_) {},
    ),
  );
}

class _WheelTab extends StatelessWidget {
  const _WheelTab({required this.color, required this.onChanged});

  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTapUp: (details) => _pickFromGlobal(context, details.localPosition),
        onPanUpdate: (details) => _pickFromGlobal(context, details.localPosition),
        child: CustomPaint(
          size: const Size(220, 220),
          painter: _WheelPainter(color: color),
        ),
      ),
    );
  }

  void _pickFromGlobal(BuildContext context, Offset local) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final global = box.localToGlobal(local);
    final center = box.size.center(Offset.zero);
    final delta = global - center;
    final radius = math.min(box.size.width, box.size.height) / 2;
    final hue = (math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360;
    final saturation = math.sqrt(delta.dx * delta.dx + delta.dy * delta.dy) / radius;
    onChanged(HSVColor.fromAHSV(1, hue, saturation.clamp(0, 1), 1).toColor());
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    final hueColors = <Color>[
      for (var i = 0; i < 360; i++)
        HSVColor.fromAHSV(1, i.toDouble(), 1, 1).toColor(),
    ];
    for (var i = 0; i < 360; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * 2 * math.pi / 360,
        2 * math.pi / 360,
        false,
        Paint()..color = hueColors[i],
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = Colors.white.withAlpha(0x55));
    final hsv = HSVColor.fromColor(color);
    final angle = hsv.hue * math.pi / 180;
    final point = center + Offset(math.cos(angle), math.sin(angle)) * radius * hsv.saturation;
    canvas.drawCircle(point, 7, Paint()..color = Colors.black);
    canvas.drawCircle(point, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.color != color;
}

class _HexTab extends StatelessWidget {
  const _HexTab({required this.controller, required this.onApplied});

  final TextEditingController controller;
  final ValueChanged<String> onApplied;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'HEX',
              hintText: '#315C55',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => onApplied(controller.text),
              child: const Text('Aplicar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorsTab extends StatelessWidget {
  const _ColorsTab({
    required this.title,
    required this.colors,
    required this.onPick,
    required this.onAdd,
    required this.empty,
  });

  final String title;
  final List<Color> colors;
  final ValueChanged<Color> onPick;
  final VoidCallback onAdd;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
              TextButton(onPressed: onAdd, child: const Text('Añadir actual')),
            ],
          ),
          const SizedBox(height: 8),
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
      ),
    );
  }
}

extension _KuiColorHex on Color {
  String toHex() => '#'
      '${red.toString().padLeft(2, '0')}'
      '${green.toString().padLeft(2, '0')}'
      '${blue.toString().padLeft(2, '0')}'
      .toUpperCase();
}

Color? _parseHex(String value) {
  final cleaned = value.trim().replaceFirst('#', '').toUpperCase();
  if (cleaned.length != 6 || !RegExp(r'^[0-9A-F]{6}$').hasMatch(cleaned)) return null;
  return Color(int.parse('FF$cleaned', radix: 16));
}

Color _onFor(Color color) =>
    color.computeLuminance() > 0.179 ? Colors.black : Colors.white;