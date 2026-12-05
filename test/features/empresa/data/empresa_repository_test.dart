import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';

import '../../../support/fake_adapter.dart';

const Map<String, Object> _empresaJson = {
  'id': 7,
  'razaoSocial': 'Acme Ltda',
  'cnpj': '11222333000181',
  'email': 'contato@acme.com',
  'situacao': 'ATIVO',
  'criadoEm': '2026-12-01T10:00:00Z',
  'atualizadoEm': '2026-12-02T10:00:00Z',
};

void main() {
  test(
    'buscarOpcoes pesquisa por razão social, só ativas e no máximo 20',
    () async {
      final adapter = FakeAdapter(
        corpo: {
          'conteudo': [_empresaJson],
          'pagina': 0,
          'tamanho': 20,
          'totalElementos': 1,
          'totalPaginas': 1,
        },
      );

      final opcoes = await EmpresaRepository(dioCom(adapter))
          .buscarOpcoes('  acme ', apenasAtivos: true);

      expect(adapter.ultima.path, '/api/empresas');
      expect(adapter.ultima.queryParameters, {
        'pagina': 0,
        'tamanho': 20,
        'razaoSocial': 'acme',
        'situacao': 'ATIVO',
      });
      expect(opcoes.single.razaoSocial, 'Acme Ltda');
    },
  );

  test('buscarOpcoes sem apenasAtivos não filtra a situação', () async {
    final adapter = FakeAdapter(
      corpo: {'conteudo': <Object>[], 'totalPaginas': 0},
    );

    await EmpresaRepository(dioCom(adapter)).buscarOpcoes('acme');

    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 20,
      'razaoSocial': 'acme',
    });
  });

  test('listar envia paginação e lê a página', () async {
    final adapter = FakeAdapter(
      corpo: {
        'conteudo': [_empresaJson],
        'pagina': 0,
        'tamanho': 10,
        'totalElementos': 1,
        'totalPaginas': 1,
      },
    );

    final pagina = await EmpresaRepository(dioCom(adapter)).listar(pagina: 2);

    expect(adapter.ultima.method, 'GET');
    expect(adapter.ultima.path, '/api/empresas');
    expect(adapter.ultima.queryParameters, {'pagina': 2, 'tamanho': 10});
    expect(pagina.conteudo.single.razaoSocial, 'Acme Ltda');
    expect(pagina.conteudo.single.situacao, Situacao.ativo);
  });

  test('listar filtra por razão social e situação', () async {
    final adapter = FakeAdapter(
      corpo: {'conteudo': <Object>[], 'totalPaginas': 0},
    );

    await EmpresaRepository(dioCom(adapter)).listar(
      filtro: const EmpresaFiltro(
        razaoSocial: 'acme',
        situacao: Situacao.inativo,
      ),
    );

    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 10,
      'razaoSocial': 'acme',
      'situacao': 'INATIVO',
    });
  });

  test('listar envia todos os filtros: CNPJ sem máscara e datas ISO', () async {
    final adapter = FakeAdapter(
      corpo: {'conteudo': <Object>[], 'totalPaginas': 0},
    );

    await EmpresaRepository(dioCom(adapter)).listar(
      filtro: EmpresaFiltro(
        razaoSocial: ' acme ',
        cnpj: '11.222.333/0001-81',
        email: 'contato@',
        situacao: Situacao.ativo,
        criadoEmDe: DateTime(2026, 1, 5),
        criadoEmAte: DateTime(2026, 12, 31),
      ),
    );

    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 10,
      'razaoSocial': 'acme',
      'cnpj': '11222333000181',
      'email': 'contato@',
      'situacao': 'ATIVO',
      'criadoEmDe': '2026-01-05',
      'criadoEmAte': '2026-12-31',
    });
  });

  test('cadastrar faz POST com o CNPJ e e-mail vazio como null', () async {
    final adapter = FakeAdapter(status: 201, corpo: _empresaJson);

    final empresa = await EmpresaRepository(dioCom(adapter)).cadastrar(
      const EmpresaForm(
        razaoSocial: 'Acme Ltda',
        cnpj: '11222333000181',
        email: '',
      ),
    );

    expect(adapter.ultima.method, 'POST');
    expect(adapter.ultima.path, '/api/empresas');
    expect(adapter.ultima.data, {
      'razaoSocial': 'Acme Ltda',
      'cnpj': '11222333000181',
      'email': null,
    });
    expect(empresa.id, 7);
  });

  test('atualizar faz PUT no id', () async {
    final adapter = FakeAdapter(corpo: _empresaJson);

    await EmpresaRepository(dioCom(adapter)).atualizar(
      7,
      const EmpresaForm(razaoSocial: 'Acme', cnpj: '11222333000181'),
    );

    expect(adapter.ultima.method, 'PUT');
    expect(adapter.ultima.path, '/api/empresas/7');
  });

  test('ativar e inativar fazem PATCH', () async {
    final adapter = FakeAdapter(corpo: _empresaJson);
    final repositorio = EmpresaRepository(dioCom(adapter));

    await repositorio.inativar(7);
    expect(adapter.ultima.method, 'PATCH');
    expect(adapter.ultima.path, '/api/empresas/7/inativar');

    await repositorio.ativar(7);
    expect(adapter.ultima.path, '/api/empresas/7/ativar');
  });

  test('erro da API vira ApiException com mensagem e campos', () async {
    final adapter = FakeAdapter(
      status: 400,
      corpo: {
        'title': 'Requisição inválida',
        'detail': 'Dados inválidos na requisição.',
        'erros': {'cnpj': 'CNPJ inválido'},
      },
    );

    await expectLater(
      EmpresaRepository(dioCom(adapter))
          .cadastrar(const EmpresaForm(razaoSocial: 'Acme', cnpj: '1')),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 400)
            .having((e) => e.errosCampos['cnpj'], 'cnpj', 'CNPJ inválido'),
      ),
    );
  });
}
