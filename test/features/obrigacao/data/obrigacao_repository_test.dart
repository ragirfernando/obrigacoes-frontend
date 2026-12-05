import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/historico_status.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

import '../../../support/fake_adapter.dart';

const Map<String, Object> _obrigacaoJson = {
  'id': 5,
  'titulo': 'DCTF março',
  'descricao': 'Entregar até o dia 20',
  'dataVencimento': '2026-03-20',
  'status': 'PENDENTE',
  'empresa': {'id': 1, 'razaoSocial': 'Acme Ltda'},
  'responsavel': {'id': 2, 'nome': 'Ana Souza'},
  'criadoEm': '2026-03-01T10:00:00Z',
  'atualizadoEm': '2026-03-02T10:00:00Z',
};

const Map<String, Object> _anexoJson = {
  'id': 9,
  'obrigacaoId': 5,
  'nomeOriginal': 'recibo.pdf',
  'contentType': 'application/pdf',
  'tamanhoBytes': 2048,
  'criadoEm': '2026-03-03T10:00:00Z',
  'urlDownload': '/api/obrigacoes/5/anexos/9/download',
};

void main() {
  group('ObrigacaoRepository', () {
    test('listar envia paginação e todos os filtros', () async {
      final adapter = FakeAdapter(
        corpo: {
          'conteudo': [_obrigacaoJson],
          'pagina': 1,
          'tamanho': 10,
          'totalElementos': 11,
          'totalPaginas': 2,
        },
      );

      final pagina = await ObrigacaoRepository(dioCom(adapter)).listar(
        pagina: 1,
        filtro: ObrigacaoFiltro(
          titulo: ' dctf ',
          descricao: ' guia ',
          status: StatusObrigacao.emAndamento,
          empresa: const EmpresaResumo(id: 1, razaoSocial: 'Acme Ltda'),
          responsavel: const ResponsavelResumo(id: 2, nome: 'Ana Souza'),
          vencimentoDe: DateTime(2026, 3),
          vencimentoAte: DateTime(2026, 3, 31),
          criadoEmDe: DateTime(2026),
          criadoEmAte: DateTime(2026, 2, 28),
        ),
      );

      expect(adapter.ultima.path, '/api/obrigacoes');
      expect(adapter.ultima.queryParameters, {
        'pagina': 1,
        'tamanho': 10,
        'titulo': 'dctf',
        'descricao': 'guia',
        'status': 'EM_ANDAMENTO',
        'empresaId': 1,
        'responsavelId': 2,
        'dataVencimentoDe': '2026-03-01',
        'dataVencimentoAte': '2026-03-31',
        'criadoEmDe': '2026-01-01',
        'criadoEmAte': '2026-02-28',
      });
      final obrigacao = pagina.conteudo.single;
      expect(obrigacao.titulo, 'DCTF março');
      expect(obrigacao.status, StatusObrigacao.pendente);
      expect(obrigacao.empresa.razaoSocial, 'Acme Ltda');
      expect(obrigacao.responsavel.nome, 'Ana Souza');
      expect(obrigacao.dataVencimento, DateTime(2026, 3, 20));
    });

    test(
      'cadastrar faz POST com data ISO e descrição vazia como null',
      () async {
        final adapter = FakeAdapter(status: 201, corpo: _obrigacaoJson);

        await ObrigacaoRepository(dioCom(adapter)).cadastrar(
          ObrigacaoForm(
            titulo: 'DCTF março',
            descricao: '',
            dataVencimento: DateTime(2026, 3, 20),
            empresaId: 1,
            responsavelId: 2,
          ),
        );

        expect(adapter.ultima.method, 'POST');
        expect(adapter.ultima.path, '/api/obrigacoes');
        expect(adapter.ultima.data, {
          'titulo': 'DCTF março',
          'descricao': null,
          'dataVencimento': '2026-03-20',
          'empresaId': 1,
          'responsavelId': 2,
        });
      },
    );

    test('atualizar faz PUT no id', () async {
      final adapter = FakeAdapter(corpo: _obrigacaoJson);

      await ObrigacaoRepository(dioCom(adapter)).atualizar(
        5,
        ObrigacaoForm(
          titulo: 'x',
          dataVencimento: DateTime(2026),
          empresaId: 1,
          responsavelId: 2,
        ),
      );

      expect(adapter.ultima.method, 'PUT');
      expect(adapter.ultima.path, '/api/obrigacoes/5');
    });

    test('alterarStatus faz PATCH com o valor da API', () async {
      final adapter = FakeAdapter(corpo: _obrigacaoJson);

      await ObrigacaoRepository(dioCom(adapter))
          .alterarStatus(5, StatusObrigacao.emAndamento);

      expect(adapter.ultima.method, 'PATCH');
      expect(adapter.ultima.path, '/api/obrigacoes/5/status');
      expect(adapter.ultima.data, {'status': 'EM_ANDAMENTO'});
    });

    test('traduz o erro 422 do fluxo de status em ApiException', () async {
      final adapter = FakeAdapter(
        status: 422,
        corpo: {'detail': 'Não é permitido retornar para um status anterior.'},
      );

      expect(
        () =>
            ObrigacaoRepository(dioCom(adapter))
                .alterarStatus(5, StatusObrigacao.pendente),
        throwsA(
          isA<ApiException>()
              .having((e) => e.status, 'status', 422)
              .having(
                (e) => e.mensagem,
                'mensagem',
                'Não é permitido retornar para um status anterior.',
              ),
        ),
      );
    });
  });

  group('histórico de status', () {
    test(
      'lê as mudanças em ordem, com a criação sem status anterior',
      () async {
        final adapter = FakeAdapter(
          corpo: [
            {
              'statusAnterior': null,
              'statusNovo': 'PENDENTE',
              'alteradoEm': '2026-12-01T13:00:00Z',
            },
            {
              'statusAnterior': 'PENDENTE',
              'statusNovo': 'EM_ANDAMENTO',
              'alteradoEm': '2026-12-03T17:20:00Z',
            },
          ],
        );

        final historico = await ObrigacaoRepository(dioCom(adapter))
            .historico(5);

        expect(adapter.ultima.method, 'GET');
        expect(adapter.ultima.path, '/api/obrigacoes/5/historico');
        expect(historico, hasLength(2));
        expect(historico[0].statusAnterior, isNull);
        expect(historico[0].statusNovo, StatusObrigacao.pendente);
        expect(
          historico[0].alteradoEm.isAtSameMomentAs(
            DateTime.utc(2026, 12, 1, 13),
          ),
          isTrue,
        );
        expect(historico[1].statusAnterior, StatusObrigacao.pendente);
        expect(historico[1].statusNovo, StatusObrigacao.emAndamento);
      },
    );

    test('datasPorEtapa guarda a data de cada etapa alcançada', () {
      final datas = datasPorEtapa([
        HistoricoStatus(
          statusNovo: StatusObrigacao.pendente,
          alteradoEm: DateTime(2026, 12),
        ),
        HistoricoStatus(
          statusAnterior: StatusObrigacao.pendente,
          statusNovo: StatusObrigacao.emAndamento,
          alteradoEm: DateTime(2026, 12, 3),
        ),
      ]);

      expect(datas, {
        StatusObrigacao.pendente: DateTime(2026, 12),
        StatusObrigacao.emAndamento: DateTime(2026, 12, 3),
      });
      expect(datas.containsKey(StatusObrigacao.concluida), isFalse);
    });
  });

  group('AnexoRepository', () {
    test('listar lê a lista de anexos da obrigação', () async {
      final adapter = FakeAdapter(corpo: [_anexoJson]);

      final anexos = await AnexoRepository(dioCom(adapter)).listar(5);

      expect(adapter.ultima.path, '/api/obrigacoes/5/anexos');
      expect(anexos.single.nomeOriginal, 'recibo.pdf');
      expect(anexos.single.tamanhoFormatado, '2.0 KB');
    });

    test('enviar faz POST multipart com o campo arquivo', () async {
      final adapter = FakeAdapter(status: 201, corpo: _anexoJson);

      final anexo = await AnexoRepository(dioCom(adapter))
          .enviar(5, 'recibo.pdf', Uint8List.fromList([1, 2, 3]));

      expect(adapter.ultima.method, 'POST');
      expect(adapter.ultima.path, '/api/obrigacoes/5/anexos');
      final form = adapter.ultima.data as FormData;
      expect(form.files.single.key, 'arquivo');
      expect(form.files.single.value.filename, 'recibo.pdf');
      expect(form.files.single.value.length, 3);
      expect(anexo.id, 9);
    });

    test('excluir faz DELETE no anexo da obrigação', () async {
      final adapter = FakeAdapter(status: 204, corpo: null);

      await AnexoRepository(dioCom(adapter)).excluir(5, 9);

      expect(adapter.ultima.method, 'DELETE');
      expect(adapter.ultima.path, '/api/obrigacoes/5/anexos/9');
    });

    test('excluir traduz o erro 422 de obrigação concluída', () async {
      final adapter = FakeAdapter(
        status: 422,
        corpo: {
          'detail': 'Anexo de obrigação concluída não pode ser excluído.',
        },
      );

      expect(
        () => AnexoRepository(dioCom(adapter)).excluir(5, 9),
        throwsA(
          isA<ApiException>()
              .having((e) => e.status, 'status', 422)
              .having(
                (e) => e.mensagem,
                'mensagem',
                'Anexo de obrigação concluída não pode ser excluído.',
              ),
        ),
      );
    });

    test('urlDownload usa o caminho devolvido pela API', () {
      final anexo = Anexo.fromJson(_anexoJson);

      expect(
        AnexoRepository(dioCom(FakeAdapter())).urlDownload(anexo),
        endsWith('/api/obrigacoes/5/anexos/9/download'),
      );
    });
  });

  group('modelos', () {
    test('StatusObrigacao segue o fluxo e para na conclusão', () {
      expect(StatusObrigacao.pendente.proximo, StatusObrigacao.emAndamento);
      expect(StatusObrigacao.emAndamento.proximo, StatusObrigacao.concluida);
      expect(StatusObrigacao.concluida.proximo, isNull);
      expect(StatusObrigacao.concluida.finalizada, isTrue);
      expect(StatusObrigacao.pendente.finalizada, isFalse);
    });

    test(
      'ObrigacaoFiltro vazio não envia nada; período invertido é detectado',
      () {
        const vazio = ObrigacaoFiltro();
        expect(vazio.toQuery(), isEmpty);
        expect(vazio.ativo, isFalse);

        final invertido = ObrigacaoFiltro(
          vencimentoDe: DateTime(2026, 5, 10),
          vencimentoAte: DateTime(2026, 5),
        );
        expect(invertido.periodoInvalido, isTrue);
        expect(invertido.ativo, isTrue);

        final cadastroInvertido = ObrigacaoFiltro(
          criadoEmDe: DateTime(2026, 5, 10),
          criadoEmAte: DateTime(2026, 5),
        );
        expect(cadastroInvertido.periodoInvalido, isTrue);
        expect(cadastroInvertido.ativo, isTrue);

        const soDescricao = ObrigacaoFiltro(descricao: ' guia ');
        expect(soDescricao.ativo, isTrue);
        expect(soDescricao.periodoInvalido, isFalse);
        expect(soDescricao.toQuery(), {'descricao': 'guia'});
      },
    );

    test('tamanhoFormatado usa B, KB e MB', () {
      Anexo com(int bytes) => Anexo(
        id: 1,
        nomeOriginal: 'a',
        contentType: '',
        tamanhoBytes: bytes,
        urlDownload: '/x',
      );
      expect(com(512).tamanhoFormatado, '512 B');
      expect(com(1536).tamanhoFormatado, '1.5 KB');
      expect(com(3 * 1024 * 1024).tamanhoFormatado, '3.0 MB');
    });
  });
}
