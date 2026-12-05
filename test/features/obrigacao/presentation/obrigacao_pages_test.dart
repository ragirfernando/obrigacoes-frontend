import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/arquivos.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

import '../../../support/pump_app.dart';

final _pendente = Obrigacao(
  id: 5,
  titulo: 'DCTF março',
  descricao: 'Entregar até o dia 20',
  dataVencimento: DateTime(2026, 3, 20),
  status: StatusObrigacao.pendente,
  empresa: const EmpresaResumo(id: 1, razaoSocial: 'Acme Ltda'),
  responsavel: const ResponsavelResumo(id: 2, nome: 'Ana Souza'),
);
final _concluida = Obrigacao(
  id: 6,
  titulo: 'Balanço 2025',
  dataVencimento: DateTime(2026, 2, 10),
  status: StatusObrigacao.concluida,
  empresa: const EmpresaResumo(id: 3, razaoSocial: 'Velha S/A'),
  responsavel: const ResponsavelResumo(id: 4, nome: 'Bruno Lima'),
);

const _acme = Empresa(
  id: 1,
  razaoSocial: 'Acme Ltda',
  cnpj: '11222333000181',
  situacao: Situacao.ativo,
);
const _velha = Empresa(
  id: 3,
  razaoSocial: 'Velha S/A',
  cnpj: '45723174000110',
  situacao: Situacao.inativo,
);
const _ana = Usuario(
  id: 2,
  nome: 'Ana Souza',
  email: 'ana@escritorio.com',
  situacao: Situacao.ativo,
);
const _bruno = Usuario(
  id: 4,
  nome: 'Bruno Lima',
  email: 'bruno@escritorio.com',
  situacao: Situacao.inativo,
);

const _recibo = Anexo(
  id: 9,
  nomeOriginal: 'recibo.pdf',
  contentType: 'application/pdf',
  tamanhoBytes: 2048,
  urlDownload: '/api/obrigacoes/5/anexos/9/download',
);

void main() {
  late MockObrigacaoRepository obrigacoes;
  late MockAnexoRepository anexos;
  late MockEmpresaRepository empresas;
  late MockUsuarioRepository usuarios;

  setUpAll(() {
    registerFallbackValue(const ObrigacaoFiltro());
    registerFallbackValue(
      ObrigacaoForm(
        titulo: 'x',
        dataVencimento: DateTime(2026),
        empresaId: 1,
        responsavelId: 1,
      ),
    );
    registerFallbackValue(StatusObrigacao.pendente);
    registerFallbackValue(_recibo);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    obrigacoes = MockObrigacaoRepository();
    anexos = MockAnexoRepository();
    empresas = MockEmpresaRepository();
    usuarios = MockUsuarioRepository();

    when(
      () => obrigacoes.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe([_pendente, _concluida]));
    when(() => obrigacoes.buscar(5)).thenAnswer((_) async => _pendente);
    when(() => anexos.listar(5)).thenAnswer((_) async => [_recibo]);
    when(() => anexos.urlDownload(any()))
        .thenReturn('http://api.test/api/obrigacoes/5/anexos/9/download');

    when(() => empresas.listarOpcoes(apenasAtivos: true))
        .thenAnswer((_) async => [_acme]);
    when(() => empresas.listarOpcoes())
        .thenAnswer((_) async => [_acme, _velha]);
    when(() => usuarios.listarOpcoes(apenasAtivos: true))
        .thenAnswer((_) async => [_ana]);
    when(() => usuarios.listarOpcoes()).thenAnswer((_) async => [_ana, _bruno]);
  });

  Future<void> abrirLista(WidgetTester tester) => pumpApp(
    tester,
    obrigacoes: obrigacoes,
    anexos: anexos,
    empresas: empresas,
    usuarios: usuarios,
    rota: '/obrigacoes',
  );

  Future<void> escolher(WidgetTester tester, Finder campo, String opcao) async {
    await tester.tap(campo);
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcao).last);
    await tester.pumpAndSettle();
  }

  group('listagem', () {
    testWidgets('mostra título, empresa, responsável e status', (tester) async {
      await abrirLista(tester);

      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('DCTF março'), findsOneWidget);
      expect(find.text('Acme Ltda'), findsOneWidget);
      expect(find.text('Ana Souza'), findsOneWidget);
      expect(find.text('20/03/2026'), findsOneWidget);
      expect(find.text('Pendente'), findsOneWidget);
      expect(find.text('Concluída'), findsOneWidget);
    });

    testWidgets('concluída não pode ser editada nem avançada', (tester) async {
      await abrirLista(tester);

      IconButton botao(String tooltip) => tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );
      expect(find.byTooltip('Editar'), findsNWidgets(2));
      expect(botao('Obrigação concluída').onPressed, isNull);
      expect(botao('Avançar para Em andamento').onPressed, isNotNull);
    });

    testWidgets('avança o status depois de confirmar e recarrega', (
      tester,
    ) async {
      when(() => obrigacoes.alterarStatus(5, StatusObrigacao.emAndamento))
          .thenAnswer((_) async => _pendente);
      await abrirLista(tester);

      await tester.tap(find.byTooltip('Avançar para Em andamento'));
      await tester.pumpAndSettle();
      expect(find.text('Avançar status'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Avançar'));
      await tester.pumpAndSettle();

      verify(() => obrigacoes.alterarStatus(5, StatusObrigacao.emAndamento))
          .called(1);
      expect(find.text('Status atualizado para Em andamento.'), findsOneWidget);
      verify(
        () => obrigacoes.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).called(2);
    });

    testWidgets('mostra o erro da API se o avanço for recusado', (
      tester,
    ) async {
      when(() => obrigacoes.alterarStatus(any(), any())).thenAnswer(
        (_) async => throw const ApiException(
          'Obrigação concluída não pode ser alterada.',
          status: 422,
        ),
      );
      await abrirLista(tester);

      await tester.tap(find.byTooltip('Avançar para Em andamento'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Avançar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Obrigação concluída não pode ser alterada.'),
        findsOneWidget,
      );
    });

    testWidgets('filtra por status e por empresa', (tester) async {
      await abrirLista(tester);

      await escolher(
        tester,
        find.byType(DropdownButtonFormField<StatusObrigacao?>),
        'Em andamento',
      );
      verify(
        () => obrigacoes.listar(
          filtro: const ObrigacaoFiltro(status: StatusObrigacao.emAndamento),
        ),
      ).called(1);

      await escolher(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is DropdownButtonFormField<int?> &&
              w.decoration.labelText == 'Empresa',
        ),
        'Velha S/A',
      );
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      verify(
        () => obrigacoes.listar(
          filtro: const ObrigacaoFiltro(
            status: StatusObrigacao.emAndamento,
            empresaId: 3,
          ),
        ),
      ).called(1);
    });

    testWidgets('filtra por descrição e limpa os filtros', (tester) async {
      await abrirLista(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Descrição'),
        'guia mensal',
      );
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      verify(
        () => obrigacoes.listar(
          filtro: const ObrigacaoFiltro(descricao: 'guia mensal'),
        ),
      ).called(1);

      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();
      expect(find.text('guia mensal'), findsNothing);
    });

    testWidgets('oferece o período de cadastro', (tester) async {
      await abrirLista(tester);

      expect(find.text('Cadastro de'), findsOneWidget);
      expect(find.text('Cadastro até'), findsOneWidget);
    });

    testWidgets('abre o detalhe ao tocar no título', (tester) async {
      await abrirLista(tester);

      await tester.tap(find.text('DCTF março'));
      await tester.pumpAndSettle();

      expect(find.text('Detalhes da obrigação'), findsOneWidget);
      expect(find.text('Anexos (1)'), findsOneWidget);
    });
  });

  group('formulário em modal', () {
    Future<void> abrirNovo(WidgetTester tester) async {
      await abrirLista(tester);
      await tester.tap(find.text('Nova obrigação'));
      await tester.pumpAndSettle();
    }

    Finder seletor(String rotulo) => find.byWidgetPredicate(
      (w) =>
          w is DropdownButtonFormField<int> && w.decoration.labelText == rotulo,
    );

    testWidgets('valida os campos obrigatórios sem chamar a API', (
      tester,
    ) async {
      await abrirNovo(tester);

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('O título é obrigatório'), findsOneWidget);
      expect(find.text('A empresa é obrigatória'), findsOneWidget);
      expect(find.text('O responsável é obrigatório'), findsOneWidget);
      expect(find.text('A data de vencimento é obrigatória'), findsOneWidget);
      verifyNever(() => obrigacoes.cadastrar(any()));
    });

    testWidgets('oferece só empresas e usuários ativos', (tester) async {
      await abrirNovo(tester);

      await tester.tap(seletor('Empresa *'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(DropdownMenuItem<int>, 'Velha S/A'),
        findsNothing,
      );
      await tester.tap(find.text('Acme Ltda').last);
      await tester.pumpAndSettle();

      await tester.tap(seletor('Responsável *'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(DropdownMenuItem<int>, 'Bruno Lima'),
        findsNothing,
      );
      expect(
        find.widgetWithText(DropdownMenuItem<int>, 'Ana Souza'),
        findsOneWidget,
      );
    });

    testWidgets('cadastra com os dados escolhidos e recarrega a lista', (
      tester,
    ) async {
      when(() => obrigacoes.cadastrar(any()))
          .thenAnswer((_) async => _pendente);
      await abrirNovo(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Título *'),
        '  GIA abril ',
      );
      await escolher(tester, seletor('Empresa *'), 'Acme Ltda');
      await escolher(tester, seletor('Responsável *'), 'Ana Souza');
      await tester.tap(find.text('Vencimento *'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      final dados =
          verify(() => obrigacoes.cadastrar(captureAny())).captured.single
              as ObrigacaoForm;
      expect(dados.titulo, 'GIA abril');
      expect(dados.empresaId, 1);
      expect(dados.responsavelId, 2);
      final hoje = DateTime.now();
      expect(dados.dataVencimento, DateTime(hoje.year, hoje.month, hoje.day));
      expect(find.text('Obrigação cadastrada.'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('edita: abre preenchido e mantém o modal se a API recusar', (
      tester,
    ) async {
      when(() => obrigacoes.atualizar(5, any())).thenAnswer(
        (_) async => throw const ApiException(
          'Empresa inativa não pode ser vinculada a uma obrigação.',
          status: 422,
        ),
      );
      await abrirLista(tester);

      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();

      expect(find.text('Editar obrigação'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.widgetWithText(TextFormField, 'Título *'),
            )
            .controller
            ?.text,
        'DCTF março',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.text('Empresa inativa não pode ser vinculada a uma obrigação.'),
        findsOneWidget,
      );
    });
  });

  group('detalhe e anexos', () {
    Future<void> abrirDetalhe(
      WidgetTester tester, {
      Future<List<ArquivoEscolhido>> Function()? selecionar,
      void Function(String)? baixar,
    }) => pumpApp(
      tester,
      obrigacoes: obrigacoes,
      anexos: anexos,
      empresas: empresas,
      usuarios: usuarios,
      selecionarArquivos: selecionar,
      baixar: baixar,
      rota: '/obrigacoes/5',
    );

    testWidgets('mostra dados, fluxo e a lista de anexos', (tester) async {
      await abrirDetalhe(tester);

      expect(find.text('DCTF março'), findsOneWidget);
      expect(find.text('Acme Ltda'), findsOneWidget);
      expect(find.text('Entregar até o dia 20'), findsOneWidget);
      expect(find.text('Avançar para Em andamento'), findsOneWidget);
      expect(find.text('Anexos (1)'), findsOneWidget);
      expect(find.text('recibo.pdf'), findsOneWidget);
      expect(find.text('2.0 KB'), findsOneWidget);
    });

    testWidgets('mostra o estado vazio dos anexos', (tester) async {
      when(() => anexos.listar(5)).thenAnswer((_) async => <Anexo>[]);
      await abrirDetalhe(tester);

      expect(find.text('Nenhum anexo enviado.'), findsOneWidget);
    });

    testWidgets('avança o status pelo detalhe', (tester) async {
      when(() => obrigacoes.alterarStatus(5, StatusObrigacao.emAndamento))
          .thenAnswer((_) async => _pendente);
      await abrirDetalhe(tester);

      await tester.tap(find.text('Avançar para Em andamento'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Avançar'));
      await tester.pumpAndSettle();

      verify(() => obrigacoes.alterarStatus(5, StatusObrigacao.emAndamento))
          .called(1);
      verify(() => obrigacoes.buscar(5)).called(2);
    });

    testWidgets('obrigação concluída não oferece avanço nem edição', (
      tester,
    ) async {
      when(() => obrigacoes.buscar(6)).thenAnswer((_) async => _concluida);
      when(() => anexos.listar(6)).thenAnswer((_) async => <Anexo>[]);
      await pumpApp(
        tester,
        obrigacoes: obrigacoes,
        anexos: anexos,
        rota: '/obrigacoes/6',
      );

      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Obrigação concluída'),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Editar'),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('envia os arquivos escolhidos e recarrega a lista', (
      tester,
    ) async {
      when(() => anexos.enviar(any(), any(), any()))
          .thenAnswer((_) async => _recibo);
      await abrirDetalhe(
        tester,
        selecionar: () async => [
          ArquivoEscolhido('a.pdf', Uint8List.fromList([1])),
          ArquivoEscolhido('b.png', Uint8List.fromList([2, 3])),
        ],
      );

      await tester.tap(find.text('Enviar arquivo'));
      await tester.pumpAndSettle();

      verify(() => anexos.enviar(5, 'a.pdf', any())).called(1);
      verify(() => anexos.enviar(5, 'b.png', any())).called(1);
      expect(find.text('2 arquivos enviados.'), findsOneWidget);
      verify(() => anexos.listar(5)).called(2);
    });

    testWidgets('não envia nada se o usuário cancelar a escolha', (
      tester,
    ) async {
      await abrirDetalhe(tester, selecionar: () async => []);

      await tester.tap(find.text('Enviar arquivo'));
      await tester.pumpAndSettle();

      verifyNever(() => anexos.enviar(any(), any(), any()));
    });

    testWidgets('mostra o erro do upload recusado', (tester) async {
      when(() => anexos.enviar(any(), any(), any())).thenAnswer(
        (_) async => throw const ApiException(
          'O arquivo enviado está vazio.',
          status: 400,
        ),
      );
      await abrirDetalhe(
        tester,
        selecionar: () async => [ArquivoEscolhido('vazio.txt', Uint8List(0))],
      );

      await tester.tap(find.text('Enviar arquivo'));
      await tester.pumpAndSettle();

      expect(
        find.text('vazio.txt: O arquivo enviado está vazio.'),
        findsOneWidget,
      );
    });

    testWidgets('exclui o anexo depois de confirmar e recarrega a lista', (
      tester,
    ) async {
      when(() => anexos.excluir(5, 9)).thenAnswer((_) async {});
      await abrirDetalhe(tester);

      await tester.tap(find.byTooltip('Excluir recibo.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir anexo'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      verify(() => anexos.excluir(5, 9)).called(1);
      expect(find.text('Anexo excluído.'), findsOneWidget);
      verify(() => anexos.listar(5)).called(2);
    });

    testWidgets('não exclui se o usuário cancelar a confirmação', (
      tester,
    ) async {
      await abrirDetalhe(tester);

      await tester.tap(find.byTooltip('Excluir recibo.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => anexos.excluir(any(), any()));
      expect(find.text('recibo.pdf'), findsOneWidget);
    });

    testWidgets('mostra o erro da API se a exclusão for recusada', (
      tester,
    ) async {
      when(() => anexos.excluir(any(), any())).thenAnswer(
        (_) async => throw const ApiException(
          'Anexo de obrigação concluída não pode ser excluído.',
          status: 422,
        ),
      );
      await abrirDetalhe(tester);

      await tester.tap(find.byTooltip('Excluir recibo.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(
        find.text('Anexo de obrigação concluída não pode ser excluído.'),
        findsOneWidget,
      );
      expect(find.text('Anexo excluído.'), findsNothing);
    });

    testWidgets('obrigação concluída não permite enviar nem excluir anexos', (
      tester,
    ) async {
      when(() => obrigacoes.buscar(6)).thenAnswer((_) async => _concluida);
      when(() => anexos.listar(6)).thenAnswer((_) async => [_recibo]);
      await pumpApp(
        tester,
        obrigacoes: obrigacoes,
        anexos: anexos,
        rota: '/obrigacoes/6',
      );

      final botao = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(
            'Obrigação concluída: anexos não podem ser excluídos',
          ),
          matching: find.byType(IconButton),
        ),
      );
      expect(botao.onPressed, isNull);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Enviar arquivo'),
            )
            .onPressed,
        isNull,
      );
      expect(find.byTooltip('Baixar recibo.pdf'), findsOneWidget);
    });

    testWidgets('baixa o anexo pela URL da API', (tester) async {
      String? baixada;
      await abrirDetalhe(tester, baixar: (url) => baixada = url);

      await tester.tap(find.byTooltip('Baixar recibo.pdf'));
      await tester.pumpAndSettle();

      expect(baixada, 'http://api.test/api/obrigacoes/5/anexos/9/download');
    });
  });
}
