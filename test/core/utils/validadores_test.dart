import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/utils/cnpj.dart';
import 'package:obrigacoes_frontend/core/utils/validadores.dart';

void main() {
  group('Validadores.cnpj', () {
    test('aceita CNPJ válido com e sem máscara', () {
      expect(Validadores.cnpj('11.222.333/0001-81'), isNull);
      expect(Validadores.cnpj('11222333000181'), isNull);
    });

    test('rejeita dígito verificador errado, tamanho e repetidos', () {
      expect(Validadores.cnpj('11.222.333/0001-82'), 'CNPJ inválido');
      expect(Validadores.cnpj('1122233300018'), 'CNPJ inválido');
      expect(Validadores.cnpj('11111111111111'), 'CNPJ inválido');
    });

    test('vazio é aceito (obrigatoriedade é outra regra)', () {
      expect(Validadores.cnpj(''), isNull);
      expect(Validadores.cnpj(null), isNull);
    });
  });

  group('Validadores.email', () {
    test('valida formato', () {
      expect(Validadores.email('contato@empresa.com.br'), isNull);
      expect(Validadores.email('sem-arroba'), 'E-mail inválido');
      expect(Validadores.email('a@b'), 'E-mail inválido');
    });

    test('vazio é aceito', () {
      expect(Validadores.email('  '), isNull);
    });
  });

  group('Validadores.obrigatorio e tamanhoMaximo', () {
    test('obrigatório rejeita vazio e espaços', () {
      expect(
        Validadores.obrigatorio(' ', mensagem: 'O nome é obrigatório'),
        'O nome é obrigatório',
      );
      expect(
        Validadores.obrigatorio('Ana', mensagem: 'O nome é obrigatório'),
        isNull,
      );
    });

    test('tamanho máximo ignora espaços nas pontas', () {
      expect(
        Validadores.tamanhoMaximo('abcd', maximo: 3, campo: 'O nome'),
        'O nome deve ter no máximo 3 caracteres',
      );
      expect(
        Validadores.tamanhoMaximo(' abc ', maximo: 3, campo: 'O nome'),
        isNull,
      );
    });
  });

  test('combinar retorna o primeiro erro', () {
    final validar = Validadores.combinar([
      (v) => Validadores.obrigatorio(v, mensagem: 'O e-mail é obrigatório'),
      Validadores.email,
    ]);

    expect(validar(''), 'O e-mail é obrigatório');
    expect(validar('x'), 'E-mail inválido');
    expect(validar('a@b.co'), isNull);
  });

  group('cnpj', () {
    test('formata parcial e completamente', () {
      expect(formatarCnpj('11'), '11');
      expect(formatarCnpj('112223'), '11.222.3');
      expect(formatarCnpj('11222333000181'), '11.222.333/0001-81');
    });

    test('trunca acima de 14 dígitos e remove não dígitos', () {
      expect(formatarCnpj('11.222.333/0001-81999'), '11.222.333/0001-81');
      expect(somenteDigitosCnpj('11.222.333/0001-81'), '11222333000181');
    });
  });
}
