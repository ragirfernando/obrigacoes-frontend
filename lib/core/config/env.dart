abstract final class Env {
  /// URL base da API REST do backend.
  ///
  /// Vazia por padrão: o front-end chama `/api/...` na mesma origem e o
  /// servidor (nginx no Docker, `web_dev_config.yaml` no `flutter run`)
  /// encaminha para o backend, evitando a necessidade de CORS.
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
}
