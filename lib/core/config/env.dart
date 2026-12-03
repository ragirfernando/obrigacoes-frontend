/// Configurações de ambiente injetadas em tempo de build via `--dart-define`.
abstract final class Env {
  /// URL base da API REST do backend.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}
