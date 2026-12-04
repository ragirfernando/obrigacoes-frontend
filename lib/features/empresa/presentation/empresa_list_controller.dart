import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';

final empresaListProvider =
    AsyncNotifierProvider<EmpresaListController, Pagina<Empresa>>(
      EmpresaListController.new,
    );

class EmpresaListController extends AsyncNotifier<Pagina<Empresa>> {
  EmpresaFiltro _filtro = const EmpresaFiltro();
  int _pagina = 0;

  EmpresaFiltro get filtro => _filtro;

  @override
  Future<Pagina<Empresa>> build() => _carregar();

  Future<Pagina<Empresa>> _carregar() => ref
      .read(empresaRepositoryProvider)
      .listar(filtro: _filtro, pagina: _pagina);

  Future<void> recarregar() async {
    // O Riverpod preserva o valor anterior durante o recarregamento.
    state = const AsyncLoading<Pagina<Empresa>>();
    state = await AsyncValue.guard(_carregar);
  }

  Future<void> aplicar(EmpresaFiltro filtro) {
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

  Future<void> alternarSituacao(Empresa empresa) async {
    final repositorio = ref.read(empresaRepositoryProvider);
    if (empresa.situacao.ativa) {
      await repositorio.inativar(empresa.id);
    } else {
      await repositorio.ativar(empresa.id);
    }
    await recarregar();
  }
}
