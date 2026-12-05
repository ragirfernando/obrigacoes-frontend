import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/shared/widgets/campo_busca.dart';

const _acme = OpcaoBusca(id: 1, rotulo: 'Acme Ltda');
const _acao = OpcaoBusca(id: 2, rotulo: 'Ação Contábil');

void main() {
  late List<String> termos;
  late List<OpcaoBusca?> escolhas;

  Future<List<OpcaoBusca>> buscar(String termo) async {
    termos.add(termo);
    return [_acme, _acao];
  }

  setUp(() {
    termos = [];
    escolhas = [];
  });

  Future<void> abrir(
    WidgetTester tester, {
    Future<List<OpcaoBusca>> Function(String)? busca,
    OpcaoBusca? selecionado,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: CampoBusca(
            rotulo: 'Empresa',
            buscar: busca ?? buscar,
            selecionado: selecionado,
            onChanged: escolhas.add,
          ),
        ),
      ),
    ),
  );

  Future<void> digitar(WidgetTester tester, String texto) async {
    await tester.enterText(find.byType(TextFormField), texto);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  String textoDoCampo(WidgetTester tester) =>
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text;

  testWidgets('com menos de 2 caracteres não consulta nem lista nada', (
    tester,
  ) async {
    await abrir(tester);

    await digitar(tester, 'a');

    expect(termos, isEmpty);
    expect(find.text('Acme Ltda'), findsNothing);
  });

  testWidgets('mostra a dica de mínimo de caracteres no placeholder', (
    tester,
  ) async {
    await abrir(tester);

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();

    expect(find.text('Digite ao menos 2 caracteres'), findsOneWidget);
  });

  testWidgets('com 2 caracteres consulta e mostra as opções', (tester) async {
    await abrir(tester);

    await digitar(tester, 'ac');

    expect(termos, ['ac']);
    expect(find.text('Acme Ltda'), findsOneWidget);
    expect(find.text('Ação Contábil'), findsOneWidget);
  });

  testWidgets('espera parar de digitar: uma consulta só, com o texto final', (
    tester,
  ) async {
    await abrir(tester);
    final campo = find.byType(TextFormField);

    await tester.enterText(campo, 'ac');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(campo, 'acm');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(campo, 'acme');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(termos, ['acme']);
  });

  testWidgets('escolher uma opção avisa o pai e preenche o campo', (
    tester,
  ) async {
    await abrir(tester);
    await digitar(tester, 'ac');

    await tester.tap(find.text('Acme Ltda'));
    await tester.pumpAndSettle();

    expect(escolhas, [_acme]);
    expect(textoDoCampo(tester), 'Acme Ltda');
    expect(termos, ['ac'], reason: 'escolher não dispara nova consulta');
  });

  testWidgets('editar o texto depois de escolher desfaz a escolha', (
    tester,
  ) async {
    await abrir(tester);
    await digitar(tester, 'ac');
    await tester.tap(find.text('Acme Ltda'));
    await tester.pumpAndSettle();

    await digitar(tester, 'Acme Lt');

    expect(escolhas, [_acme, null]);
  });

  testWidgets('abre preenchido com a opção selecionada, sem consultar', (
    tester,
  ) async {
    await abrir(tester, selecionado: _acme);
    await tester.pumpAndSettle();

    expect(textoDoCampo(tester), 'Acme Ltda');
    expect(termos, isEmpty);
  });

  testWidgets('falha na busca não quebra o campo', (tester) async {
    await abrir(
      tester,
      busca: (_) async => throw const ApiException('fora do ar', status: 500),
    );

    await digitar(tester, 'ac');

    expect(tester.takeException(), isNull);
    expect(find.text('Acme Ltda'), findsNothing);
  });
}
