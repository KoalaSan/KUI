import 'kui_settings_models.dart';

/// Persistencia implementada por la app (p. ej. shared_preferences, secure
/// storage o una base de datos). El paquete no impone dependencias.
abstract class KuiSettingsStore {
  /// Devuelve los ajustes guardados o null si no hay nada.
  Future<KuiSettings?> load();

  /// Persiste un conjunto completo de ajustes.
  Future<void> save(KuiSettings settings);
}

/// Almacén en memoria para previews, tests y apps sin persistencia.
class MemorySettingsStore implements KuiSettingsStore {
  KuiSettings? _value;

  @override
  Future<KuiSettings?> load() async => _value;

  @override
  Future<void> save(KuiSettings settings) async => _value = settings;
}