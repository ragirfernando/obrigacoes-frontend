import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';

final obrigacaoListProvider =
    AsyncNotifierProvider<ObrigacaoListController, Pagina<Obrigacao>>(
      ObrigacaoListController.new,
    );

class ObrigacaoListController extends AsyncNotifier<Pagina<Obrigacao>> {
  ObrigacaoFiltro _filtro = const ObrigacaoFiltro();
  int _pagina = 0;

  ObrigacaoFiltro get filtro => _filtro;

  @override
  Future<Pagina<Obrigacao>> build() => _carregar();

  Future<Pagina<Obrigacao>> _carregar() => ref
      .read(obrigacaoRepositoryProvider)
      .listar(filtro: _filtro, pagina: _pagina);

  Future<void> recarregar() async {
    state = const AsyncLoading<Pagina<Obrigacao>>();
    state = await AsyncValue.guard(_carregar);
  }

  Future<void> aplicar(ObrigacaoFiltro filtro) {
    _filtro = filtro;
    _pagina = 0;
    return recarregar();
  }

  Future<void> irParaPagina(int pagina) {
    _pagina = pagina;
    return recarregar();
  }
}
