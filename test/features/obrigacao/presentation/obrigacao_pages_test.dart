import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/arquivos.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/historico_status.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_form_dialog.dart';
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
// Vence bem no futuro: continua válida para edição em qualquer dia de hoje.
final _pendenteEmDia = Obrigacao(
  id: 5,
  titulo: 'DCTF março',
  descricao: 'Entregar até o dia 20',
  dataVencimento: DateTime(2099, 3, 20),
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
    when(() => obrigacoes.historico(any())).thenAnswer(
      (_) async => [
        HistoricoStatus(
          statusNovo: StatusObrigacao.pendente,
          alteradoEm: DateTime(2026, 12, 1, 10),
        ),
      ],
    );
    when(() => anexos.listar(5)).thenAnswer((_) async => [_recibo]);
    when(() => anexos.urlDownload(any()))
        .thenReturn('http://api.test/api/obrigacoes/5/anexos/9/download');

    // Simula a API: filtra por "contém" e, com apenasAtivos, tira os inativos.
    when(
      () => empresas.buscarOpcoes(
        any(),
        apenasAtivos: any(named: 'apenasAtivos'),
      ),
    ).thenAnswer((invocacao) async {
      final termo = (invocacao.positionalArguments.first as String)
          .toLowerCase();
      final apenasAtivos = invocacao.namedArguments[#apenasAtivos] as bool;
      return [
        for (final e in [_acme, _velha])
          if (e.razaoSocial.toLowerCase().contains(termo) &&
              (!apenasAtivos || e.situacao == Situacao.ativo))
            e,
      ];
    });
    when(
      () => usuarios.buscarOpcoes(
        any(),
        apenasAtivos: any(named: 'apenasAtivos'),
      ),
    ).thenAnswer((invocacao) async {
      final termo = (invocacao.positionalArguments.first as String)
          .toLowerCase();
      final apenasAtivos = invocacao.namedArguments[#apenasAtivos] as bool;
      return [
        for (final u in [_ana, _bruno])
          if (u.nome.toLowerCase().contains(termo) &&
              (!apenasAtivos || u.situacao == Situacao.ativo))
            u,
      ];
    });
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

  /// Digita no campo de busca e espera o debounce antes de olhar o resultado.
  Future<void> digitar(WidgetTester tester, String rotulo, String texto) async {
    await tester.enterText(find.widgetWithText(TextFormField, rotulo), texto);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  /// Digita no campo de busca e escolhe a opção que aparece na lista.
  Future<void> buscarEEscolher(
    WidgetTester tester,
    String rotulo,
    String texto,
    String opcao,
  ) async {
    await digitar(tester, rotulo, texto);
    await tester.tap(find.text(opcao).last);
    await tester.pumpAndSettle();
  }

  group('listagem', () {
    testWidgets('recarrega ao voltar para a tela', (tester) async {
      when(() => empresas.listar())
          .thenAnswer((_) async => paginaDe(<Empresa>[]));
      await abrirLista(tester);

      await navegarPara(tester, '/empresas');
      await navegarPara(tester, '/obrigacoes');

      verify(() => obrigacoes.listar()).called(2);
    });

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

      // No filtro, inativos também aparecem, marcados como tal.
      await buscarEEscolher(tester, 'Empresa', 've', 'Velha S/A (inativo)');
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      verify(() => empresas.buscarOpcoes('ve')).called(1);
      verify(
        () => obrigacoes.listar(
          filtro: const ObrigacaoFiltro(
            status: StatusObrigacao.emAndamento,
            empresa: EmpresaResumo(id: 3, razaoSocial: 'Velha S/A (inativo)'),
          ),
        ),
      ).called(1);
    });

    testWidgets('filtra por responsável, inclusive inativo', (tester) async {
      await abrirLista(tester);

      await buscarEEscolher(
        tester,
        'Responsável',
        'br',
        'Bruno Lima (inativo)',
      );
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      verify(
        () => obrigacoes.listar(
          filtro: const ObrigacaoFiltro(
            responsavel: ResponsavelResumo(id: 4, nome: 'Bruno Lima (inativo)'),
          ),
        ),
      ).called(1);
    });

    testWidgets('limpar zera a empresa escolhida no filtro', (tester) async {
      await abrirLista(tester);
      await buscarEEscolher(tester, 'Empresa', 've', 'Velha S/A (inativo)');

      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextFormField>(
              find.widgetWithText(TextFormField, 'Empresa'),
            )
            .controller!
            .text,
        isEmpty,
      );
      verify(obrigacoes.listar).called(greaterThanOrEqualTo(1));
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

    testWidgets('não deixa escolher vencimento anterior a hoje', (
      tester,
    ) async {
      await abrirNovo(tester);

      await tester.tap(find.text('Vencimento *'));
      await tester.pumpAndSettle();
      final ontem = hoje().subtract(const Duration(days: 1));

      // O calendário abre em hoje e não oferece o dia anterior.
      expect(find.text('${hoje().day}'), findsWidgets);
      final calendario = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(calendario.firstDate, hoje());
      expect(calendario.firstDate.isAfter(ontem), isTrue);
    });

    testWidgets('só pesquisa com 2 ou mais caracteres', (tester) async {
      await abrirNovo(tester);

      await digitar(tester, 'Empresa *', 'a');
      await digitar(tester, 'Responsável *', 'a');

      verifyNever(
        () => empresas.buscarOpcoes(
          any(),
          apenasAtivos: any(named: 'apenasAtivos'),
        ),
      );
      verifyNever(
        () => usuarios.buscarOpcoes(
          any(),
          apenasAtivos: any(named: 'apenasAtivos'),
        ),
      );
    });

    testWidgets('oferece só empresas e usuários ativos', (tester) async {
      await abrirNovo(tester);
      // A tabela atrás do modal já mostra "Velha S/A" e "Bruno Lima".
      final velhaNaTela = find.text('Velha S/A').evaluate().length;
      final brunoNaTela = find.text('Bruno Lima').evaluate().length;

      await digitar(tester, 'Empresa *', 've');
      await digitar(tester, 'Responsável *', 'br');

      verify(() => empresas.buscarOpcoes('ve', apenasAtivos: true)).called(1);
      verify(() => usuarios.buscarOpcoes('br', apenasAtivos: true)).called(1);
      expect(find.text('Velha S/A'), findsNWidgets(velhaNaTela));
      expect(find.text('Bruno Lima'), findsNWidgets(brunoNaTela));
      expect(find.text('Velha S/A (inativo)'), findsNothing);

      // A lista de um campo fecha quando o foco vai para o outro: confere um
      // de cada vez. Cada nome aparece também na tabela atrás do modal.
      await digitar(tester, 'Empresa *', 'ac');
      expect(find.text('Acme Ltda'), findsNWidgets(2));
      await digitar(tester, 'Responsável *', 'an');
      expect(find.text('Ana Souza'), findsNWidgets(2));
    });

    testWidgets('editar o texto depois de escolher exige escolher de novo', (
      tester,
    ) async {
      await abrirNovo(tester);
      await buscarEEscolher(tester, 'Empresa *', 'ac', 'Acme Ltda');

      await digitar(tester, 'Empresa *', 'Acme Lt');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('A empresa é obrigatória'), findsOneWidget);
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
      await buscarEEscolher(tester, 'Empresa *', 'ac', 'Acme Ltda');
      await buscarEEscolher(tester, 'Responsável *', 'an', 'Ana Souza');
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

    testWidgets('edição de obrigação vencida mantém o vencimento', (
      tester,
    ) async {
      when(() => obrigacoes.atualizar(any(), any()))
          .thenAnswer((_) async => _pendente);
      await abrirLista(tester);

      // _pendente venceu em 2026-03-20, antes de hoje: muda só o título.
      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Título *'),
        'Título corrigido',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text(erroVencimentoAnterior), findsNothing);
      final dados =
          verify(() => obrigacoes.atualizar(any(), captureAny()))
                  .captured
                  .single
              as ObrigacaoForm;
      expect(dados.titulo, 'Título corrigido');
      expect(dados.dataVencimento, _pendente.dataVencimento);
    });

    testWidgets('na edição, o calendário não oferece datas passadas', (
      tester,
    ) async {
      await abrirLista(tester);
      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();

      // O calendário abre em hoje, mesmo com o vencimento antigo no campo.
      await tester.tap(find.text('Vencimento *'));
      await tester.pumpAndSettle();
      final calendario = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(calendario.firstDate, hoje());
      expect(calendario.initialDate, hoje());
    });

    testWidgets('edita: abre preenchido e mantém o modal se a API recusar', (
      tester,
    ) async {
      when(
        () => obrigacoes.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer((_) async => paginaDe([_pendenteEmDia]));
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
      expect(
        tester
            .widget<TextFormField>(
              find.widgetWithText(TextFormField, 'Empresa *'),
            )
            .controller
            ?.text,
        'Acme Ltda',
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

    testWidgets('mostra a data de cada etapa já alcançada no fluxo', (
      tester,
    ) async {
      when(() => obrigacoes.buscar(5)).thenAnswer(
        (_) async => Obrigacao(
          id: 5,
          titulo: 'DCTF março',
          dataVencimento: DateTime(2026, 3, 20),
          status: StatusObrigacao.emAndamento,
          empresa: const EmpresaResumo(id: 1, razaoSocial: 'Acme Ltda'),
          responsavel: const ResponsavelResumo(id: 2, nome: 'Ana Souza'),
        ),
      );
      when(() => obrigacoes.historico(5)).thenAnswer(
        (_) async => [
          HistoricoStatus(
            statusNovo: StatusObrigacao.pendente,
            alteradoEm: DateTime(2026, 12, 1, 10),
          ),
          HistoricoStatus(
            statusAnterior: StatusObrigacao.pendente,
            statusNovo: StatusObrigacao.emAndamento,
            alteradoEm: DateTime(2026, 12, 3, 14, 20),
          ),
        ],
      );
      await abrirDetalhe(tester);

      expect(find.text('01/12/2026 10:00'), findsOneWidget);
      expect(find.text('03/12/2026 14:20'), findsOneWidget);
      // Concluída ainda não aconteceu: nenhuma data para ela.
      expect(
        find.textContaining(RegExp(r'\d{2}/\d{2}/\d{4} \d{2}:\d{2}')),
        findsNWidgets(2),
      );
    });

    testWidgets('chips e setas do fluxo ficam alinhados na mesma linha', (
      tester,
    ) async {
      when(() => obrigacoes.buscar(5)).thenAnswer(
        (_) async => Obrigacao(
          id: 5,
          titulo: 'DCTF março',
          dataVencimento: DateTime(2026, 3, 20),
          status: StatusObrigacao.emAndamento,
          empresa: const EmpresaResumo(id: 1, razaoSocial: 'Acme Ltda'),
          responsavel: const ResponsavelResumo(id: 2, nome: 'Ana Souza'),
        ),
      );
      when(() => obrigacoes.historico(5)).thenAnswer(
        (_) async => [
          HistoricoStatus(
            statusNovo: StatusObrigacao.pendente,
            alteradoEm: DateTime(2026, 12, 1, 10),
          ),
          HistoricoStatus(
            statusAnterior: StatusObrigacao.pendente,
            statusNovo: StatusObrigacao.emAndamento,
            alteradoEm: DateTime(2026, 12, 3, 14, 20),
          ),
        ],
      );
      await abrirDetalhe(tester);

      double centroY(Finder f) => tester.getCenter(f).dy;
      final pendente = centroY(find.widgetWithText(Chip, 'Pendente'));
      final andamento = centroY(find.widgetWithText(Chip, 'Em andamento'));
      final concluida = centroY(find.widgetWithText(Chip, 'Concluída'));
      expect(andamento, closeTo(pendente, 0.5));
      expect(concluida, closeTo(pendente, 0.5));
      final setas = find.byIcon(Icons.chevron_right);
      expect(setas, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(centroY(setas.at(i)), closeTo(pendente, 0.5));
      }
    });

    testWidgets('recarrega o histórico depois de avançar o status', (
      tester,
    ) async {
      when(() => obrigacoes.alterarStatus(5, StatusObrigacao.emAndamento))
          .thenAnswer((_) async => _pendente);
      await abrirDetalhe(tester);
      verify(() => obrigacoes.historico(5)).called(1);

      await tester.tap(find.text('Avançar para Em andamento'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Avançar'));
      await tester.pumpAndSettle();

      verify(() => obrigacoes.historico(5)).called(1);
    });

    testWidgets('sem o histórico, o detalhe continua funcionando sem datas', (
      tester,
    ) async {
      when(() => obrigacoes.historico(5)).thenAnswer(
        (_) async => throw const ApiException('fora do ar', status: 500),
      );
      await abrirDetalhe(tester);

      expect(find.text('DCTF março'), findsOneWidget);
      expect(find.text('Em andamento'), findsWidgets);
      expect(
        find.textContaining(RegExp(r'\d{2}/\d{2}/\d{4} \d{2}:\d{2}')),
        findsNothing,
      );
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
