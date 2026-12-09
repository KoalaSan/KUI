import 'package:flutter/material.dart';

import 'kui_theme.dart';

/// Tarjeta con la geometría y las superficies de KUI.
class KuiCard extends StatelessWidget {
  const KuiCard({
    super.key,
    this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.style = KuiStyle.minimal,
  });

  final Widget? child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final KuiStyle style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = kuiMetrics(style).radius;
    final content = Padding(padding: padding, child: child);
    if (onTap == null) {
      return Card(
        color: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        child: content,
      );
    }
    return Card(
      color: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// Fila de ajustes con icono opcional, título, apoyo y acción.
class KuiSettingsRow extends StatelessWidget {
  const KuiSettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class KuiLoading extends StatelessWidget {
  const KuiLoading({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (label != null) ...[
            const SizedBox(height: 8),
            Text(label!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class KuiEmptyState extends StatelessWidget {
  const KuiEmptyState({super.key, required this.title, this.description, this.action});

  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (description != null) ...[
              const SizedBox(height: 4),
              Text(description!, textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}

class KuiErrorState extends StatelessWidget {
  const KuiErrorState({super.key, required this.title, this.description, this.action});

  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) =>
      KuiEmptyState(title: title, description: description, action: action);
}

class KuiStyleSelector extends StatelessWidget {
  const KuiStyleSelector({super.key, required this.selected, required this.onSelected});

  final KuiStyle selected;
  final ValueChanged<KuiStyle> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final style in KuiStyle.values)
          ChoiceChip(
            label: Text(_label(style)),
            selected: style == selected,
            onSelected: (_) => onSelected(style),
          ),
      ],
    );
  }

  String _label(KuiStyle style) => switch (style) {
        KuiStyle.minimal => 'Minimalista',
        KuiStyle.egirl => 'E-girl',
        KuiStyle.kawaii => 'Kawaii',
      };
}

class KuiModeSelector extends StatelessWidget {
  const KuiModeSelector({super.key, required this.selected, required this.onSelected});

  final KuiMode selected;
  final ValueChanged<KuiMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final mode in KuiMode.values)
          ChoiceChip(
            label: Text(_label(mode)),
            selected: mode == selected,
            onSelected: (_) => onSelected(mode),
          ),
      ],
    );
  }

  String _label(KuiMode mode) => switch (mode) {
        KuiMode.light => 'Claro',
        KuiMode.dark => 'Oscuro',
        KuiMode.system => 'Sistema',
      };
}