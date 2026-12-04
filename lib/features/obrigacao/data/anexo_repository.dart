import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/config/env.dart';
import 'package:obrigacoes_frontend/core/http/api_client.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';

final anexoRepositoryProvider = Provider<AnexoRepository>(
  (ref) => AnexoRepository(ref.watch(dioProvider)),
);

class AnexoRepository {
  new(this._dio);

  final Dio _dio;

  String _caminho(int obrigacaoId) => '/api/obrigacoes/$obrigacaoId/anexos';

  Future<List<Anexo>> listar(int obrigacaoId) => requisitar(() async {
    final resposta = await _dio.get<List<dynamic>>(_caminho(obrigacaoId));
    return (resposta.data ?? const [])
        .cast<Map<String, dynamic>>()
        .map(Anexo.fromJson)
        .toList(growable: false);
  });

  Future<Anexo> enviar(int obrigacaoId, String nome, Uint8List bytes) =>
      requisitar(() async {
        final resposta = await _dio.post<Map<String, dynamic>>(
          _caminho(obrigacaoId),
          data: FormData.fromMap({
            'arquivo': MultipartFile.fromBytes(bytes, filename: nome),
          }),
        );
        return Anexo.fromJson(resposta.data!);
      });

  Future<void> excluir(int obrigacaoId, int anexoId) =>
      requisitar(() => _dio.delete<void>('${_caminho(obrigacaoId)}/$anexoId'));

  String urlDownload(Anexo anexo) => '${Env.apiBaseUrl}${anexo.urlDownload}';
}
