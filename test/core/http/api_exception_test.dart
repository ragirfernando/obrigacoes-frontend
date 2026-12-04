import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';

DioException _erro({
  int? status,
  Object? corpo,
  DioExceptionType tipo = DioExceptionType.badResponse,
}) {
  final requisicao = RequestOptions(path: '/api/teste');
  return DioException(
    requestOptions: requisicao,
    type: tipo,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: requisicao,
            statusCode: status,
            data: corpo,
          ),
  );
}

void main() {
  group('ApiException.fromDio', () {
    test('usa o detail do ProblemDetail e os erros por campo', () {
      final erro = ApiException.fromDio(
        _erro(
          status: 400,
          corpo: {
            'title': 'Requisição inválida',
            'detail': 'Dados inválidos na requisição.',
            'erros': {'cnpj': 'CNPJ inválido', 'razaoSocial': 'Obrigatória'},
          },
        ),
      );

      expect(erro.status, 400);
      expect(erro.mensagem, 'Dados inválidos na requisição.');
      expect(erro.errosCampos, {
        'cnpj': 'CNPJ inválido',
        'razaoSocial': 'Obrigatória',
      });
    });

    test('usa o detail de um conflito (409)', () {
      final erro = ApiException.fromDio(
        _erro(
          status: 409,
          corpo: {
            'title': 'Conflito',
            'detail': 'Já existe uma empresa cadastrada com o CNPJ 1',
          },
        ),
      );

      expect(erro.status, 409);
      expect(erro.mensagem, 'Já existe uma empresa cadastrada com o CNPJ 1');
      expect(erro.errosCampos, isEmpty);
    });

    test('cai para o title quando não há detail', () {
      final erro = ApiException.fromDio(
        _erro(status: 422, corpo: {'title': 'Regra de negócio violada'}),
      );

      expect(erro.mensagem, 'Regra de negócio violada');
    });

    test('usa mensagem por status quando o corpo não é JSON', () {
      expect(
        ApiException.fromDio(_erro(status: 500, corpo: '<html/>')).mensagem,
        'Erro no servidor. Tente novamente mais tarde.',
      );
      expect(
        ApiException.fromDio(_erro(status: 404)).mensagem,
        'Registro não encontrado.',
      );
    });

    test('trata falha de conexão', () {
      final erro = ApiException.fromDio(
        _erro(tipo: DioExceptionType.connectionError),
      );

      expect(erro.status, isNull);
      expect(erro.mensagem, contains('Não foi possível conectar'));
    });

    test('trata timeout', () {
      final erro = ApiException.fromDio(
        _erro(tipo: DioExceptionType.receiveTimeout),
      );

      expect(erro.mensagem, contains('demorou para responder'));
    });

    test(
      'sem resposta e tipo desconhecido é tratado como falta de conexão',
      () {
        final erro = ApiException.fromDio(
          _erro(tipo: DioExceptionType.unknown),
        );

        expect(erro.mensagem, contains('Não foi possível conectar'));
      },
    );
  });

  group('requisitar', () {
    test('converte DioException em ApiException', () {
      expect(
        requisitar<void>(() async => throw _erro(status: 404)),
        throwsA(isA<ApiException>()),
      );
    });

    test('repassa o resultado em caso de sucesso', () async {
      expect(await requisitar(() async => 42), 42);
    });
  });

  group('mensagemDeErro', () {
    test('usa a mensagem da ApiException', () {
      expect(mensagemDeErro(const ApiException('Falhou')), 'Falhou');
    });

    test('usa texto genérico para outros erros', () {
      expect(mensagemDeErro(StateError('x')), contains('erro inesperado'));
    });
  });
}
