import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/main.dart';

void main() {
  testWidgets('ObrigacoesApp renderiza a tela inicial', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ObrigacoesApp()));

    expect(find.text('Obrigações'), findsOneWidget);
  });
}
