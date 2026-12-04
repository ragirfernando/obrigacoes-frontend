import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/shared/widgets/formulario_dialog.dart';

Future<void> _abrir(
  WidgetTester tester, {
  bool salvando = false,
  String? erro,
  VoidCallback? onSalvar,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: FormularioDialog(
          titulo: 'Nova coisa',
          icone: Icons.add,
          salvando: salvando,
          erro: erro,
          onSalvar: onSalvar ?? () {},
          extraCabecalho: const Text('Selo'),
          child: const Text('campos'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('mostra título, selo, campos e botões', (tester) async {
    await _abrir(tester);

    expect(find.text('Nova coisa'), findsOneWidget);
    expect(find.text('Selo'), findsOneWidget);
    expect(find.text('campos'), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('Salvar chama o callback', (tester) async {
    var salvou = false;
    await _abrir(tester, onSalvar: () => salvou = true);

    await tester.tap(find.text('Salvar'));

    expect(salvou, isTrue);
  });

  testWidgets('enquanto salva, desabilita botões e mostra o spinner', (
    tester,
  ) async {
    var salvou = false;
    await _abrir(tester, salvando: true, onSalvar: () => salvou = true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Salvar'), warnIfMissed: false);
    expect(salvou, isFalse);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Cancelar'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.close),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('exibe a mensagem geral de erro', (tester) async {
    await _abrir(tester, erro: 'Conflito: já existe.');

    expect(find.text('Conflito: já existe.'), findsOneWidget);
  });
}
