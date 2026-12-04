import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/app.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/router/app_router.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';

class MockEmpresaRepository extends Mock implements EmpresaRepository;

class MockUsuarioRepository extends Mock implements UsuarioRepository;

Pagina<T> paginaDe<T>(List<T> itens) => Pagina(
  conteudo: itens,
  pagina: 0,
  tamanho: 10,
  totalElementos: itens.length,
  totalPaginas: 1,
);

Future<void> pumpApp(
  WidgetTester tester, {
  MockEmpresaRepository? empresas,
  MockUsuarioRepository? usuarios,
  String rota = '/empresas',
}) async {
  // Tela de desktop: a barra de filtros sempre visível ocupa espaço.
  // Largo o bastante para a tabela caber com a fonte de teste (Ahem).
  tester.view.physicalSize = const Size(2400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        routerProvider.overrideWithValue(criarRouter(initialLocation: rota)),
        if (empresas != null)
          empresaRepositoryProvider.overrideWithValue(empresas),
        if (usuarios != null)
          usuarioRepositoryProvider.overrideWithValue(usuarios),
      ],
      child: const ObrigacoesApp(),
    ),
  );
  await tester.pumpAndSettle();
}
