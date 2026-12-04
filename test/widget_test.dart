import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

import 'support/pump_app.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const EmpresaFiltro());
    registerFallbackValue(const UsuarioFiltro());
  });

  testWidgets('abre em Empresas e navega para Usuários pelo menu', (
    tester,
  ) async {
    final empresas = MockEmpresaRepository();
    final usuarios = MockUsuarioRepository();
    when(
      () => empresas.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe(<Empresa>[]));
    when(
      () => usuarios.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe(<Usuario>[]));

    await pumpApp(tester, empresas: empresas, usuarios: usuarios, rota: '/');

    expect(find.text('Nenhuma empresa encontrada.'), findsOneWidget);

    await tester.tap(find.text('Usuários'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum usuário encontrado.'), findsOneWidget);
  });

  testWidgets('menu lateral recolhe e expande', (tester) async {
    final empresas = MockEmpresaRepository();
    when(
      () => empresas.listar(
        filtro: any(named: 'filtro'),
        pagina: any(named: 'pagina'),
      ),
    ).thenAnswer((_) async => paginaDe(<Empresa>[]));
    await pumpApp(tester, empresas: empresas);

    expect(find.text('Usuários'), findsOneWidget);
    // Nome do produto no cabeçalho + item do menu.
    expect(find.text('Obrigações'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Recolher menu'));
    await tester.pumpAndSettle();
    expect(find.text('Usuários'), findsNothing);
    expect(find.text('Obrigações'), findsNothing);
    expect(find.byTooltip('Usuários'), findsOneWidget);

    await tester.tap(find.byTooltip('Expandir menu'));
    await tester.pumpAndSettle();
    expect(find.text('Usuários'), findsOneWidget);
  });
}
