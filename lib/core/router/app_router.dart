import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:obrigacoes_frontend/features/empresa/presentation/empresa_list_page.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_detalhe_page.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_list_page.dart';
import 'package:obrigacoes_frontend/features/usuario/presentation/usuario_list_page.dart';
import 'package:obrigacoes_frontend/shared/widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) => criarRouter());

/// Rotas do app. Cadastro e edição acontecem em modais sobre as listagens,
/// por isso só existem as rotas das listagens.
GoRouter criarRouter({String initialLocation = '/empresas'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/empresas'),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(localizacao: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/obrigacoes',
          builder: (_, _) => const ObrigacaoListPage(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) => ObrigacaoDetalhePage(
                id: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        GoRoute(path: '/empresas', builder: (_, _) => const EmpresaListPage()),
        GoRoute(path: '/usuarios', builder: (_, _) => const UsuarioListPage()),
      ],
    ),
  ],
);
