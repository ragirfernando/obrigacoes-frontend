import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';

final usuarioListProvider =
    AsyncNotifierProvider<UsuarioListController, Pagina<Usuario>>(
      UsuarioListController.new,
    );

class UsuarioListController extends AsyncNotifier<Pagina<Usuario>> {
  UsuarioFiltro _filtro = const UsuarioFiltro();
  int _pagina = 0;

  UsuarioFiltro get filtro => _filtro;

  @override
  Future<Pagina<Usuario>> build() => _carregar();

  Future<Pagina<Usuario>> _carregar() => ref
      .read(usuarioRepositoryProvider)
      .listar(filtro: _filtro, pagina: _pagina);

  Future<void> recarregar() async {
    // O Riverpod preserva o valor anterior durante o recarregamento.
    state = const AsyncLoading<Pagina<Usuario>>();
    state = await AsyncValue.guard(_carregar);
  }

  Future<void> aplicar(UsuarioFiltro filtro) {
    _filtro = filtro;
    _pagina = 0;
    return recarregar();
  }

  Future<void> filtrarSituacao(Situacao? situacao) {
    _filtro = _filtro.copyWith(situacao: () => situacao);
    _pagina = 0;
    return recarregar();
  }

  Future<void> irParaPagina(int pagina) {
    _pagina = pagina;
    return recarregar();
  }

  Future<void> alternarSituacao(Usuario usuario) async {
    final repositorio = ref.read(usuarioRepositoryProvider);
    if (usuario.situacao.ativa) {
      await repositorio.inativar(usuario.id);
    } else {
      await repositorio.ativar(usuario.id);
    }
    await recarregar();
  }
}
