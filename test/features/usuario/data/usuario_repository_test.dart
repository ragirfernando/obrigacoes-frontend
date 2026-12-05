import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';

import '../../../support/fake_adapter.dart';

const Map<String, Object> _usuarioJson = {
  'id': 3,
  'nome': 'Ana Souza',
  'email': 'ana@escritorio.com',
  'situacao': 'INATIVO',
};

void main() {
  test('buscarOpcoes pesquisa por nome, só ativos e no máximo 20', () async {
    final adapter = FakeAdapter(
      corpo: {
        'conteudo': [_usuarioJson],
        'pagina': 0,
        'tamanho': 20,
        'totalElementos': 1,
        'totalPaginas': 1,
      },
    );

    final opcoes = await UsuarioRepository(dioCom(adapter))
        .buscarOpcoes(' ana ', apenasAtivos: true);

    expect(adapter.ultima.path, '/api/usuarios');
    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 20,
      'nome': 'ana',
      'situacao': 'ATIVO',
    });
    expect(opcoes.single.nome, 'Ana Souza');
  });

  test('buscarOpcoes sem apenasAtivos não filtra a situação', () async {
    final adapter = FakeAdapter(
      corpo: {'conteudo': <Object>[], 'totalPaginas': 0},
    );

    await UsuarioRepository(dioCom(adapter)).buscarOpcoes('ana');

    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 20,
      'nome': 'ana',
    });
  });

  test('listar filtra por nome e situação e lê a página', () async {
    final adapter = FakeAdapter(
      corpo: {
        'conteudo': [_usuarioJson],
        'pagina': 0,
        'tamanho': 10,
        'totalElementos': 1,
        'totalPaginas': 1,
      },
    );

    final pagina = await UsuarioRepository(dioCom(adapter)).listar(
      filtro: UsuarioFiltro(
        nome: 'ana',
        email: 'ana@',
        situacao: Situacao.inativo,
        criadoEmDe: DateTime(2026, 3, 9),
        criadoEmAte: DateTime(2026, 3, 20),
      ),
    );

    expect(adapter.ultima.path, '/api/usuarios');
    expect(adapter.ultima.queryParameters, {
      'pagina': 0,
      'tamanho': 10,
      'nome': 'ana',
      'email': 'ana@',
      'situacao': 'INATIVO',
      'criadoEmDe': '2026-03-09',
      'criadoEmAte': '2026-03-20',
    });
    expect(pagina.conteudo.single.situacao, Situacao.inativo);
  });

  test(
    'cadastrar, atualizar, ativar e inativar usam os endpoints certos',
    () async {
      final adapter = FakeAdapter(corpo: _usuarioJson);
      final repositorio = UsuarioRepository(dioCom(adapter));
      const dados = UsuarioForm(nome: 'Ana Souza', email: 'ana@escritorio.com');

      await repositorio.cadastrar(dados);
      expect(adapter.ultima.method, 'POST');
      expect(adapter.ultima.path, '/api/usuarios');
      expect(adapter.ultima.data, {
        'nome': 'Ana Souza',
        'email': 'ana@escritorio.com',
      });

      await repositorio.atualizar(3, dados);
      expect(adapter.ultima.method, 'PUT');
      expect(adapter.ultima.path, '/api/usuarios/3');

      await repositorio.ativar(3);
      expect(adapter.ultima.method, 'PATCH');
      expect(adapter.ultima.path, '/api/usuarios/3/ativar');

      await repositorio.inativar(3);
      expect(adapter.ultima.path, '/api/usuarios/3/inativar');
    },
  );
}
