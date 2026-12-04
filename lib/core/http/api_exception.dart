import 'package:dio/dio.dart';

/// Erro de uma chamada à API, já traduzido em mensagem para o usuário.
///
/// O backend responde erros no formato ProblemDetail (RFC 7807):
/// `title`, `detail` e, em erros de validação, o mapa `erros`
/// (campo → mensagem), exposto aqui em [errosCampos].
class ApiException implements Exception {
  const new(this.mensagem, {this.status, this.errosCampos = const {}});

  factory fromDio(DioException erro) {
    switch (erro.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'O servidor demorou para responder. Tente novamente.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Não foi possível conectar ao servidor. '
          'Verifique se a API está em execução.',
        );
      case DioExceptionType.cancel:
        return const ApiException('A requisição foi cancelada.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case DioExceptionType.badResponse:
        break;
    }

    final status = erro.response?.statusCode;
    final corpo = erro.response?.data;
    if (corpo is Map<String, dynamic>) {
      final detalhe = _texto(corpo['detail']) ?? _texto(corpo['title']);
      return ApiException(
        detalhe ?? mensagemPorStatus(status),
        status: status,
        errosCampos: _erros(corpo['erros']),
      );
    }
    if (status == null) {
      return const ApiException(
        'Não foi possível conectar ao servidor. '
        'Verifique se a API está em execução.',
      );
    }
    return ApiException(mensagemPorStatus(status), status: status);
  }

  final String mensagem;

  final int? status;

  final Map<String, String> errosCampos;

  static String mensagemPorStatus(int? status) => switch (status) {
    400 => 'Requisição inválida.',
    404 => 'Registro não encontrado.',
    409 => 'Conflito: já existe um registro com esses dados.',
    422 => 'A operação viola uma regra de negócio.',
    final int s when s >= 500 =>
      'Erro no servidor. Tente novamente mais tarde.',
    _ => 'Ocorreu um erro inesperado.',
  };

  static String? _texto(Object? valor) =>
      valor is String && valor.trim().isNotEmpty ? valor : null;

  static Map<String, String> _erros(Object? valor) {
    if (valor is! Map) return const {};
    return {
      for (final entrada in valor.entries)
        if (entrada.value != null) '${entrada.key}': '${entrada.value}',
    };
  }

  @override
  String toString() => mensagem;
}

Future<T> requisitar<T>(Future<T> Function() chamada) async {
  try {
    return await chamada();
  } on DioException catch (erro) {
    throw ApiException.fromDio(erro);
  }
}

String mensagemDeErro(Object erro) => erro is ApiException
    ? erro.mensagem
    : 'Ocorreu um erro inesperado. Tente novamente.';
