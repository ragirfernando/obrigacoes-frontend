import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/http/api_client.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';

final empresaRepositoryProvider = Provider<EmpresaRepository>(
  (ref) => EmpresaRepository(ref.watch(dioProvider)),
);

class EmpresaRepository {
  new(this._dio);

  static const tamanhoPagina = 10;
  static const tamanhoBusca = 20;
  static const _caminho = '/api/empresas';

  final Dio _dio;

  Future<Pagina<Empresa>> listar({
    EmpresaFiltro filtro = const EmpresaFiltro(),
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
    return Pagina.fromJson(resposta.data!, Empresa.fromJson);
  });

  /// Busca por razão social (contém, sem diferenciar maiúsculas) para os campos
  /// de seleção. Traz só as primeiras [tamanhoBusca] correspondências; com
  /// [apenasAtivos], inativas nem chegam a ser oferecidas.
  Future<List<Empresa>> buscarOpcoes(
    String termo, {
    bool apenasAtivos = false,
  }) async {
    final pagina = await listar(
      filtro: EmpresaFiltro(
        razaoSocial: termo,
        situacao: apenasAtivos ? Situacao.ativo : null,
      ),
      tamanho: tamanhoBusca,
    );
    return pagina.conteudo;
  }

  Future<Empresa> buscar(int id) => requisitar(() async {
    final resposta = await _dio.get<Map<String, dynamic>>('$_caminho/$id');
    return Empresa.fromJson(resposta.data!);
  });

  Future<Empresa> cadastrar(EmpresaForm dados) => requisitar(() async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      _caminho,
      data: dados.toJson(),
    );
    return Empresa.fromJson(resposta.data!);
  });

  Future<Empresa> atualizar(int id, EmpresaForm dados) => requisitar(() async {
    final resposta = await _dio.put<Map<String, dynamic>>(
      '$_caminho/$id',
      data: dados.toJson(),
    );
    return Empresa.fromJson(resposta.data!);
  });

  Future<Empresa> ativar(int id) => _alterarSituacao(id, 'ativar');

  Future<Empresa> inativar(int id) => _alterarSituacao(id, 'inativar');

  Future<Empresa> _alterarSituacao(int id, String acao) => requisitar(() async {
    final resposta = await _dio.patch<Map<String, dynamic>>(
      '$_caminho/$id/$acao',
    );
    return Empresa.fromJson(resposta.data!);
  });
}
