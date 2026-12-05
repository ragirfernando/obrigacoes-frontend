import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/http/api_client.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

final usuarioRepositoryProvider = Provider<UsuarioRepository>(
  (ref) => UsuarioRepository(ref.watch(dioProvider)),
);

class UsuarioRepository {
  new(this._dio);

  static const tamanhoPagina = 10;
  static const tamanhoBusca = 20;
  static const _caminho = '/api/usuarios';

  final Dio _dio;

  Future<Pagina<Usuario>> listar({
    UsuarioFiltro filtro = const UsuarioFiltro(),
    int pagina = 0,
    int tamanho = tamanhoPagina,
  }) => requisitar(() async {
    final resposta = await _dio.get<Map<String, dynamic>>(
      _caminho,
      queryParameters: {
        'pagina': pagina,
        'tamanho': tamanho,
        ...filtro.toQuery(),
      },
    );
    return Pagina.fromJson(resposta.data!, Usuario.fromJson);
  });

  /// Busca por nome (contém, sem diferenciar maiúsculas) para os campos de
  /// seleção. Traz só as primeiras [tamanhoBusca] correspondências; com
  /// [apenasAtivos], inativos nem chegam a ser oferecidos.
  Future<List<Usuario>> buscarOpcoes(
    String termo, {
    bool apenasAtivos = false,
  }) async {
    final pagina = await listar(
      filtro: UsuarioFiltro(
        nome: termo,
        situacao: apenasAtivos ? Situacao.ativo : null,
      ),
      tamanho: tamanhoBusca,
    );
    return pagina.conteudo;
  }

  Future<Usuario> buscar(int id) => requisitar(() async {
    final resposta = await _dio.get<Map<String, dynamic>>('$_caminho/$id');
    return Usuario.fromJson(resposta.data!);
  });

  Future<Usuario> cadastrar(UsuarioForm dados) => requisitar(() async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      _caminho,
      data: dados.toJson(),
    );
    return Usuario.fromJson(resposta.data!);
  });

  Future<Usuario> atualizar(int id, UsuarioForm dados) => requisitar(() async {
    final resposta = await _dio.put<Map<String, dynamic>>(
      '$_caminho/$id',
      data: dados.toJson(),
    );
    return Usuario.fromJson(resposta.data!);
  });

  Future<Usuario> ativar(int id) => _alterarSituacao(id, 'ativar');

  Future<Usuario> inativar(int id) => _alterarSituacao(id, 'inativar');

  Future<Usuario> _alterarSituacao(int id, String acao) => requisitar(() async {
    final resposta = await _dio.patch<Map<String, dynamic>>(
      '$_caminho/$id/$acao',
    );
    return Usuario.fromJson(resposta.data!);
  });
}
