import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:obrigacoes_frontend/app.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/router/app_router.dart';
import 'package:obrigacoes_frontend/core/utils/arquivos.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_providers.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';

class MockEmpresaRepository extends Mock implements EmpresaRepository;

class MockUsuarioRepository extends Mock implements UsuarioRepository;

class MockObrigacaoRepository extends Mock implements ObrigacaoRepository;

class MockAnexoRepository extends Mock implements AnexoRepository;

Pagina<T> paginaDe<T>(List<T> itens) => Pagina(
  conteudo: itens,
  pagina: 0,
  tamanho: 10,
  totalElementos: itens.length,
  totalPaginas: 1,
);

/// Troca de tela como o menu faz, pelo router do app.
Future<void> navegarPara(WidgetTester tester, String rota) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(rota);
  await tester.pumpAndSettle();
}

Future<void> pumpApp(
  WidgetTester tester, {
  MockEmpresaRepository? empresas,
  MockUsuarioRepository? usuarios,
  MockObrigacaoRepository? obrigacoes,
  MockAnexoRepository? anexos,
  Future<List<ArquivoEscolhido>> Function()? selecionarArquivos,
  void Function(String url)? baixar,
  String rota = '/empresas',
}) async {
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
        if (obrigacoes != null)
          obrigacaoRepositoryProvider.overrideWithValue(obrigacoes),
        if (anexos != null) anexoRepositoryProvider.overrideWithValue(anexos),
        if (selecionarArquivos != null)
          seletorArquivosProvider.overrideWithValue(selecionarArquivos),
        if (baixar != null) baixarArquivoProvider.overrideWithValue(baixar),
      ],
      child: const ObrigacoesApp(),
    ),
  );
  await tester.pumpAndSettle();
}
