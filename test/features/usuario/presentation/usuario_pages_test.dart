import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

import '../../../support/pump_app.dart';

const _ativo = Usuario(
  id: 1,
  nome: 'Ana Souza',
  email: 'ana@escritorio.com',
  situacao: Situacao.ativo,
);
const _inativo = Usuario(
  id: 2,
  nome: 'Bruno Lima',
  email: 'bruno@escritorio.com',
  situacao: Situacao.inativo,
);

void main() {
  late MockUsuarioRepository repositorio;

  setUpAll(() {
    registerFallbackValue(const UsuarioFiltro());
    registerFallbackValue(const UsuarioForm(nome: 'x', email: 'x@x.co'));
  });

  setUp(() {
    repositorio = MockUsuarioRepository();
    when(
      () => repositorio.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe([_ativo, _inativo]));
  });

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  group('listagem', () {
    testWidgets('recarrega ao voltar para a tela', (tester) async {
      final empresas = MockEmpresaRepository();
      when(empresas.listar).thenAnswer((_) async => paginaDe(<Empresa>[]));
      await pumpApp(
        tester,
        usuarios: repositorio,
        empresas: empresas,
        rota: '/usuarios',
      );

      await navegarPara(tester, '/empresas');
      await navegarPara(tester, '/usuarios');

      verify(() => repositorio.listar()).called(2);
    });

    testWidgets('mostra a situação Ativo/Inativo de cada usuário', (
      tester,
    ) async {
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      expect(find.text('Ana Souza'), findsOneWidget);
      expect(find.text('bruno@escritorio.com'), findsOneWidget);
      expect(find.text('Ativo'), findsOneWidget);
      expect(find.text('Inativo'), findsOneWidget);
    });

    testWidgets('mostra a mensagem de erro da API', (tester) async {
      when(
        () => repositorio.listar(
          filtro: any(named: 'filtro'),
          pagina: any(named: 'pagina'),
        ),
      ).thenAnswer(
        (_) async =>
            throw const ApiException('Não foi possível conectar ao servidor.'),
      );
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      expect(
        find.text('Não foi possível conectar ao servidor.'),
        findsOneWidget,
      );
    });

    testWidgets('inativa depois de confirmar', (tester) async {
      when(() => repositorio.inativar(1)).thenAnswer(
        (_) async => const Usuario(
          id: 1,
          nome: 'Ana Souza',
          email: 'ana@escritorio.com',
          situacao: Situacao.inativo,
        ),
      );
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      await tester.tap(find.byTooltip('Inativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Inativar'));
      await tester.pumpAndSettle();

      verify(() => repositorio.inativar(1)).called(1);
      expect(find.text('Usuário inativado.'), findsOneWidget);
    });

    testWidgets('ativa um usuário inativo', (tester) async {
      when(() => repositorio.ativar(2)).thenAnswer((_) async => _ativo);
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      await tester.tap(find.byTooltip('Ativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Ativar'));
      await tester.pumpAndSettle();

      verify(() => repositorio.ativar(2)).called(1);
    });

    testWidgets('exibe o erro da API quando a operação é recusada', (
      tester,
    ) async {
      when(() => repositorio.inativar(1)).thenAnswer(
        (_) async => throw const ApiException(
          'Usuário responsável por obrigações em aberto.',
          status: 422,
        ),
      );
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      await tester.tap(find.byTooltip('Inativar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Inativar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Usuário responsável por obrigações em aberto.'),
        findsOneWidget,
      );
    });
  });

  group('filtros', () {
    testWidgets('busca rápida filtra por nome', (tester) async {
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      await tester.enterText(find.byType(TextField).first, 'ana');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      verify(() => repositorio.listar(filtro: const UsuarioFiltro(nome: 'ana')))
          .called(1);
    });

    testWidgets('filtros aplicam e-mail e período e Limpar volta ao padrão', (
      tester,
    ) async {
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');
      expect(find.widgetWithText(TextField, 'CNPJ'), findsNothing);

      await tester.enterText(find.widgetWithText(TextField, 'E-mail'), 'ana@');
      await tester.tap(find.text('Cadastro até'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      final agora = DateTime.now();
      verify(
        () => repositorio.listar(
          filtro: UsuarioFiltro(
            email: 'ana@',
            criadoEmAte: DateTime(agora.year, agora.month, agora.day),
          ),
        ),
      ).called(1);

      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();

      // Carga inicial + Limpar.
      verify(() => repositorio.listar()).called(2);
    });
  });

  group('formulário em modal', () {
    Future<void> abrirNovo(WidgetTester tester) async {
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');
      await tester.tap(find.text('Novo usuário'));
      await tester.pumpAndSettle();
    }

    testWidgets('abre sobre a listagem e Cancelar fecha sem chamar a API', (
      tester,
    ) async {
      await abrirNovo(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Novo usuário'), findsWidgets);
      expect(find.text('Ana Souza'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      verifyNever(() => repositorio.cadastrar(any()));
    });

    testWidgets('valida campos localmente sem chamar a API', (tester) async {
      await abrirNovo(tester);

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('O nome é obrigatório'), findsOneWidget);
      expect(find.text('O e-mail é obrigatório'), findsOneWidget);
      verifyNever(() => repositorio.cadastrar(any()));
    });

    testWidgets('cadastra, fecha o modal e recarrega a listagem', (
      tester,
    ) async {
      when(() => repositorio.cadastrar(any())).thenAnswer((_) async => _ativo);
      await abrirNovo(tester);

      await tester.enterText(campo('Nome *'), 'Ana Souza');
      await tester.enterText(campo('E-mail *'), 'ana@escritorio.com');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      verify(() => repositorio.cadastrar(any())).called(1);
      expect(find.text('Usuário cadastrado.'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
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
          'Já existe um usuário com o e-mail ana@escritorio.com',
          status: 409,
          errosCampos: {'email': 'E-mail já cadastrado'},
        ),
      );
      await abrirNovo(tester);

      await tester.enterText(campo('Nome *'), 'Ana Souza');
      await tester.enterText(campo('E-mail *'), 'ana@escritorio.com');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('E-mail já cadastrado'), findsOneWidget);
      expect(
        find.text('Já existe um usuário com o e-mail ana@escritorio.com'),
        findsOneWidget,
      );
    });

    testWidgets('edita: abre preenchido e salva com PUT', (tester) async {
      when(() => repositorio.atualizar(1, any()))
          .thenAnswer((_) async => _ativo);
      await pumpApp(tester, usuarios: repositorio, rota: '/usuarios');

      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();

      expect(find.text('Editar usuário'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(campo('Nome *')).controller?.text,
        'Ana Souza',
      );

      await tester.enterText(campo('Nome *'), 'Ana Maria Souza');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      final dados =
          verify(() => repositorio.atualizar(1, captureAny())).captured.single
              as UsuarioForm;
      expect(dados.nome, 'Ana Maria Souza');
      expect(find.text('Usuário atualizado.'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });
  });
}
