import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/http/api_client.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/historico_status.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

final obrigacaoRepositoryProvider = Provider<ObrigacaoRepository>(
  (ref) => ObrigacaoRepository(ref.watch(dioProvider)),
);

class ObrigacaoRepository {
  new(this._dio);

  static const tamanhoPagina = 10;
  static const _caminho = '/api/obrigacoes';

  final Dio _dio;

  Future<Pagina<Obrigacao>> listar({
    ObrigacaoFiltro filtro = const ObrigacaoFiltro(),
    int pagina = 0,
  }) => requisitar(() async {
    final resposta = await _dio.get<Map<String, dynamic>>(
      _caminho,
      queryParameters: {
        'pagina': pagina,
        'tamanho': tamanhoPagina,
        ...filtro.toQuery(),
      },
    );
    return Pagina.fromJson(resposta.data!, Obrigacao.fromJson);
  });

  Future<Obrigacao> buscar(int id) => requisitar(() async {
    final resposta = await _dio.get<Map<String, dynamic>>('$_caminho/$id');
    return Obrigacao.fromJson(resposta.data!);
  });

  /// Mudanças de status em ordem cronológica (a primeira é a criação).
  Future<List<HistoricoStatus>> historico(int id) => requisitar(() async {
    final resposta = await _dio.get<List<dynamic>>('$_caminho/$id/historico');
    return (resposta.data ?? const [])
        .cast<Map<String, dynamic>>()
        .map(HistoricoStatus.fromJson)
        .toList(growable: false);
  });

  Future<Obrigacao> cadastrar(ObrigacaoForm dados) => requisitar(() async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      _caminho,
      data: dados.toJson(),
    );
    return Obrigacao.fromJson(resposta.data!);
  });

  Future<Obrigacao> atualizar(int id, ObrigacaoForm dados) =>
      requisitar(() async {
        final resposta = await _dio.put<Map<String, dynamic>>(
          '$_caminho/$id',
          data: dados.toJson(),
        );
        return Obrigacao.fromJson(resposta.data!);
      });

  Future<Obrigacao> alterarStatus(int id, StatusObrigacao status) =>
      requisitar(() async {
        final resposta = await _dio.patch<Map<String, dynamic>>(
          '$_caminho/$id/status',
          data: {'status': status.valor},
        );
        return Obrigacao.fromJson(resposta.data!);
      });
}
