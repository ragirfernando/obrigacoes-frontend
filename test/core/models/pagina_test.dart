import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';

void main() {
  test('Pagina.fromJson lê o formato PaginaResponse do backend', () {
    final pagina = Pagina<int>.fromJson({
      'conteudo': [
        {'n': 1},
        {'n': 2},
      ],
      'pagina': 1,
      'tamanho': 2,
      'totalElementos': 5,
      'totalPaginas': 3,
    }, (json) => json['n'] as int);

    expect(pagina.conteudo, [1, 2]);
    expect(pagina.temAnterior, isTrue);
    expect(pagina.temProxima, isTrue);
    expect(pagina.primeiroItem, 3);
    expect(pagina.ultimoItem, 4);
  });

  test('Pagina vazia não tem itens nem navegação', () {
    final pagina = Pagina<int>.fromJson({
      'conteudo': <Object>[],
      'pagina': 0,
      'tamanho': 10,
      'totalElementos': 0,
      'totalPaginas': 0,
    }, (json) => 0);

    expect(pagina.vazia, isTrue);
    expect(pagina.temAnterior, isFalse);
    expect(pagina.temProxima, isFalse);
    expect(pagina.primeiroItem, 0);
  });

  test('Situacao converte valores da API e rejeita desconhecidos', () {
    expect(Situacao.fromJson('ATIVO'), Situacao.ativo);
    expect(Situacao.fromJson('INATIVO').ativa, isFalse);
    expect(() => Situacao.fromJson('X'), throwsFormatException);
  });
}
