import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/presentation/empresa_filtro_bar.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

import '../../../support/pump_app.dart';

const _ativa = Empresa(
  id: 1,
  razaoSocial: 'Acme Ltda',
  cnpj: '11222333000181',
  email: 'contato@acme.com',
  situacao: Situacao.ativo,
);
const _inativa = Empresa(
  id: 2,
  razaoSocial: 'Velha S/A',
  cnpj: '45723174000110',
  situacao: Situacao.inativo,
);

void main() {
  late MockEmpresaRepository repositorio;

  setUpAll(() {
    registerFallbackValue(const EmpresaFiltro());
    registerFallbackValue(const EmpresaForm(razaoSocial: 'x', cnpj: '1'));
  });

  setUp(() {
    repositorio = MockEmpresaRepository();
    when(
      () => repositorio.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe([_ativa, _inativa]));
  });

  Future<void> escolherSituacao(WidgetTester tester, String opcao) async {
    await tester.tap(find.byType(DropdownButtonFormField<Situacao?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcao).last);
    await tester.pumpAndSettle();
  }

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  group('listagem', () {
    testWidgets('recarrega ao voltar para a tela, mantendo o filtro', (
      tester,
    ) async {
      final usuarios = MockUsuarioRepository();
      when(usuarios.listar).thenAnswer((_) async => paginaDe(<Usuario>[]));
      await pumpApp(tester, empresas: repositorio, usuarios: usuarios);
      await escolherSituacao(tester, 'Inativo');

      await navegarPara(tester, '/usuarios');
      await navegarPara(tester, '/empresas');

      // Uma busca ao aplicar o filtro e outra ao voltar, com o mesmo filtro.
      verify(
        () => repositorio.listar(
          filtro: const EmpresaFiltro(situacao: Situacao.inativo),
        ),
      ).called(2);
      expect(find.text('Velha S/A'), findsOneWidget);
    });

    testWidgets('mostra a situação Ativo/Inativo de cada empresa', (
      tester,
    ) async {
      await pumpApp(tester, empresas: repositorio);

      expect(find.text('Acme Ltda'), findsOneWidget);
      expect(find.text('Velha S/A'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Razão social'), findsOneWidget);
      expect(find.text('11.222.333/0001-81'), findsOneWidget);
      expect(find.text('contato@acme.com'), findsOneWidget);
      expect(find.text('Ativo'), findsOneWidget);
      expect(find.text('Inativo'), findsOneWidget);
      expect(find.byTooltip('Inativar'), findsOneWidget);
      expect(find.byTooltip('Ativar'), findsOneWidget);
    });

    testWidgets('mostra a mensagem de erro da API e permite tentar de novo', (
      tester,
    ) async {
      when(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer(
        (_) async => throw const ApiException(
          'Erro no servidor. Tente novamente mais tarde.',
          status: 500,
        ),
      );
      await pumpApp(tester, empresas: repositorio);

      expect(
        find.text('Erro no servidor. Tente novamente mais tarde.'),
        findsOneWidget,
      );

      when(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer((_) async => paginaDe([_ativa]));
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Acme Ltda'), findsOneWidget);
    });

    testWidgets('mostra estado vazio', (tester) async {
      when(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer((_) async => paginaDe(<Empresa>[]));
      await pumpApp(tester, empresas: repositorio);

      expect(find.text('Nenhuma empresa encontrada.'), findsOneWidget);
    });

    testWidgets('filtra por situação e por texto', (tester) async {
      await pumpApp(tester, empresas: repositorio);

      await escolherSituacao(tester, 'Inativo');
      verify(
        () => repositorio.listar(
          filtro: const EmpresaFiltro(situacao: Situacao.inativo),
        ),
      ).called(1);

      await tester.enterText(find.byType(TextField).first, 'velha');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      verify(
        () => repositorio.listar(
          filtro: const EmpresaFiltro(
            razaoSocial: 'velha',
            situacao: Situacao.inativo,
          ),
        ),
      ).called(1);
    });

    testWidgets('mostra mensagem específica quando o filtro não acha nada', (
      tester,
    ) async {
      await pumpApp(tester, empresas: repositorio);
      when(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer((_) async => paginaDe(<Empresa>[]));

      await escolherSituacao(tester, 'Inativo');

      expect(
        find.text('Nenhuma empresa encontrada para os filtros.'),
        findsOneWidget,
      );
    });
  });

  group('filtros', () {
    Finder painelCampo(String rotulo) => find.widgetWithText(TextField, rotulo);

    Future<void> abrirPainel(WidgetTester tester) async {
      await pumpApp(tester, empresas: repositorio);
    }

    testWidgets('os campos ficam sempre visíveis: CNPJ, e-mail e período', (
      tester,
    ) async {
      await abrirPainel(tester);

      expect(painelCampo('CNPJ'), findsOneWidget);
      expect(painelCampo('E-mail'), findsOneWidget);
      expect(find.text('Cadastro de'), findsOneWidget);
      expect(find.text('Cadastro até'), findsOneWidget);
      expect(find.text('Aplicar'), findsOneWidget);
      expect(find.text('Limpar'), findsOneWidget);
    });

    testWidgets('Aplicar envia CNPJ e e-mail', (tester) async {
      await abrirPainel(tester);

      await tester.enterText(painelCampo('CNPJ'), '11222333000181');
      await tester.enterText(painelCampo('E-mail'), 'contato@');
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      verify(
        () => repositorio.listar(
          filtro: const EmpresaFiltro(
            cnpj: '11.222.333/0001-81',
            email: 'contato@',
          ),
        ),
      ).called(1);
    });

    testWidgets('escolher a data inicial pelo seletor filtra o período', (
      tester,
    ) async {
      await abrirPainel(tester);

      await tester.tap(find.text('Cadastro de'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      final agora = DateTime.now();
      verify(
        () => repositorio.listar(
          filtro: EmpresaFiltro(
            criadoEmDe: DateTime(agora.year, agora.month, agora.day),
          ),
        ),
      ).called(1);
    });

    testWidgets('Limpar zera os campos e recarrega sem filtros', (
      tester,
    ) async {
      await abrirPainel(tester);
      await tester.enterText(painelCampo('E-mail'), 'contato@');
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();

      // Carga inicial + Limpar (ambos com o filtro vazio, o padrão).
      verify(() => repositorio.listar()).called(2);
      expect(
        tester.widget<TextField>(painelCampo('E-mail')).controller?.text,
        isEmpty,
      );
    });

    testWidgets('período invertido mostra erro e não consulta a API', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmpresaFiltroBar(
              filtro: EmpresaFiltro(
                criadoEmDe: DateTime(2026, 5, 10),
                criadoEmAte: DateTime(2026, 5),
              ),
              onAplicar: (_) => fail('não deveria aplicar'),
            ),
          ),
        ),
      );

      expect(
        find.text('A data final deve ser igual ou posterior à inicial'),
        findsOneWidget,
      );
      await tester.tap(find.text('Aplicar'));
      await tester.pump();
    });
  });

  group('ações da listagem', () {
    testWidgets('inativa depois de confirmar', (tester) async {
      when(() => repositorio.inativar(1)).thenAnswer(
        (_) async => const Empresa(
          id: 1,
          razaoSocial: 'Acme Ltda',
          cnpj: '11222333000181',
          situacao: Situacao.inativo,
        ),
      );
      await pumpApp(tester, empresas: repositorio);

      await tester.tap(find.byTooltip('Inativar'));
      await tester.pumpAndSettle();
      expect(find.text('Inativar empresa'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Inativar'));
      await tester.pumpAndSettle();

      verify(() => repositorio.inativar(1)).called(1);
      expect(find.text('Empresa inativada.'), findsOneWidget);
    });

    testWidgets('não inativa se o usuário cancelar', (tester) async {
      await pumpApp(tester, empresas: repositorio);

      await tester.tap(find.byTooltip('Inativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => repositorio.inativar(any()));
    });

    testWidgets('ativa uma empresa inativa', (tester) async {
      when(() => repositorio.ativar(2)).thenAnswer((_) async => _ativa);
      await pumpApp(tester, empresas: repositorio);

      await tester.tap(find.byTooltip('Ativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Ativar'));
      await tester.pumpAndSettle();

      verify(() => repositorio.ativar(2)).called(1);
      expect(find.text('Empresa ativada.'), findsOneWidget);
    });

    testWidgets('exibe o erro da API quando a inativação é recusada', (
      tester,
    ) async {
      when(() => repositorio.inativar(1)).thenAnswer(
        (_) async => throw const ApiException(
          'A empresa possui obrigações em andamento.',
          status: 422,
        ),
      );
      await pumpApp(tester, empresas: repositorio);

      await tester.tap(find.byTooltip('Inativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Inativar'));
      await tester.pumpAndSettle();

      expect(
        find.text('A empresa possui obrigações em andamento.'),
        findsOneWidget,
      );
    });
  });

  group('formulário em modal', () {
    Future<void> abrirNovo(WidgetTester tester) async {
      await pumpApp(tester, empresas: repositorio);
      await tester.tap(find.text('Nova empresa'));
      await tester.pumpAndSettle();
    }

    testWidgets('abre sobre a listagem e Cancelar fecha sem chamar a API', (
      tester,
    ) async {
      await abrirNovo(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Nova empresa'), findsWidgets);
      expect(find.text('Acme Ltda'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      verifyNever(() => repositorio.cadastrar(any()));
    });

    testWidgets('valida campos localmente sem chamar a API', (tester) async {
      await abrirNovo(tester);

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('A razão social é obrigatória'), findsOneWidget);
      expect(find.text('O CNPJ é obrigatório'), findsOneWidget);
      verifyNever(() => repositorio.cadastrar(any()));

      await tester.enterText(campo('CNPJ *'), '11222333000182');
      await tester.enterText(campo('E-mail'), 'invalido');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('CNPJ inválido'), findsOneWidget);
      expect(find.text('E-mail inválido'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('aplica a máscara no CNPJ enquanto digita', (tester) async {
      await abrirNovo(tester);

      await tester.enterText(campo('CNPJ *'), '11222333000181');

      expect(
        tester.widget<TextFormField>(campo('CNPJ *')).controller?.text,
        '11.222.333/0001-81',
      );
    });

    testWidgets('cadastra, fecha o modal e recarrega a listagem', (
      tester,
    ) async {
      when(() => repositorio.cadastrar(any())).thenAnswer((_) async => _ativa);
      await abrirNovo(tester);

      await tester.enterText(campo('Razão social *'), '  Acme Ltda ');
      await tester.enterText(campo('CNPJ *'), '11222333000181');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      final dados =
          verify(() => repositorio.cadastrar(captureAny())).captured.single
              as EmpresaForm;
      expect(dados.razaoSocial, 'Acme Ltda');
      expect(dados.cnpj, '11222333000181');
      expect(find.text('Empresa cadastrada.'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      // 1 carga inicial + 1 recarga após salvar.
      verify(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).called(2);
    });

    testWidgets('mantém o modal aberto e mostra os erros retornados pela API', (
      tester,
    ) async {
      when(() => repositorio.cadastrar(any())).thenAnswer(
        (_) async => throw const ApiException(
          'Já existe uma empresa cadastrada com o CNPJ 11222333000181',
          status: 409,
          errosCampos: {'cnpj': 'CNPJ já cadastrado'},
        ),
      );
      await abrirNovo(tester);

      await tester.enterText(campo('Razão social *'), 'Acme Ltda');
      await tester.enterText(campo('CNPJ *'), '11222333000181');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('CNPJ já cadastrado'), findsOneWidget);
      expect(
        find.text('Já existe uma empresa cadastrada com o CNPJ 11222333000181'),
        findsOneWidget,
      );

      await tester.enterText(campo('CNPJ *'), '11222333000191');
      await tester.pump();
      expect(find.text('CNPJ já cadastrado'), findsNothing);
    });

    testWidgets('edita: abre preenchido e salva com PUT', (tester) async {
      when(() => repositorio.atualizar(1, any()))
          .thenAnswer((_) async => _ativa);
      await pumpApp(tester, empresas: repositorio);

      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();

      expect(find.text('Editar empresa'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(campo('Razão social *')).controller?.text,
        'Acme Ltda',
      );
      expect(find.text('11.222.333/0001-81'), findsWidgets);
      expect(find.text('contato@acme.com'), findsWidgets);

      await tester.enterText(campo('Razão social *'), 'Acme Brasil Ltda');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      final dados =
          verify(() => repositorio.atualizar(1, captureAny())).captured.single
              as EmpresaForm;
      expect(dados.razaoSocial, 'Acme Brasil Ltda');
      expect(dados.cnpj, '11222333000181');
      expect(find.text('Empresa atualizada.'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });
  });
}
