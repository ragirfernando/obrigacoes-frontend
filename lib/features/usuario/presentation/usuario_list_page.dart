import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/features/usuario/presentation/usuario_filtro_bar.dart';
import 'package:obrigacoes_frontend/features/usuario/presentation/usuario_form_dialog.dart';
import 'package:obrigacoes_frontend/features/usuario/presentation/usuario_list_controller.dart';
import 'package:obrigacoes_frontend/shared/widgets/erro_view.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/paginacao_bar.dart';
import 'package:obrigacoes_frontend/shared/widgets/situacao_chip.dart';
import 'package:obrigacoes_frontend/shared/widgets/tabela_dados.dart';

class UsuarioListPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UsuarioListPage> createState() => _UsuarioListPageState();
}

class _UsuarioListPageState extends ConsumerState<UsuarioListPage> {
  @override
  void initState() {
    super.initState();
    // O provider guarda a última carga entre as navegações. Ao voltar para a
    // tela, busca de novo mantendo filtro e página. Na primeira entrada o
    // build() do controller já está buscando, então não repete a chamada.
    if (ref.read(usuarioListProvider).hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(ref.read(usuarioListProvider.notifier).recarregar());
      });
    }
  }

  Future<void> _alternarSituacao(
    BuildContext context,
    WidgetRef ref,
    Usuario usuario,
  ) async {
    final inativando = usuario.situacao.ativa;
    final confirmado = await confirmar(
      context,
      titulo: inativando ? 'Inativar usuário' : 'Ativar usuário',
      mensagem: inativando
          ? '${usuario.nome} não poderá ser atribuído a novas obrigações, '
                'mas continuará disponível para consulta.'
          : '${usuario.nome} voltará a poder ser atribuído a novas '
                'obrigações.',
      confirmar: inativando ? 'Inativar' : 'Ativar',
    );
    if (!confirmado || !context.mounted) return;

    try {
      await ref.read(usuarioListProvider.notifier).alternarSituacao(usuario);
      if (context.mounted) {
        mostrarSucesso(
          context,
          inativando ? 'Usuário inativado.' : 'Usuário ativado.',
        );
      }
    } on ApiException catch (erro) {
      if (context.mounted) mostrarErro(context, erro.mensagem);
    }
  }

  Future<void> _abrirFormulario(
    BuildContext context,
    WidgetRef ref, {
    Usuario? usuario,
  }) async {
    final salvo = await abrirUsuarioForm(context, usuario: usuario);
    if (salvo) {
      await ref.read(usuarioListProvider.notifier).recarregar();
    }
  }

  static const _colunas = [
    DataColumn(label: Text('Nome')),
    DataColumn(label: Text('E-mail')),
    DataColumn(label: Text('Cadastro')),
    DataColumn(label: Text('Situação')),
    DataColumn(
      label: Text('Ações'),
      headingRowAlignment: MainAxisAlignment.end,
    ),
  ];

  DataRow _linha(BuildContext context, WidgetRef ref, Usuario usuario) =>
      DataRow(
        cells: [
          DataCell(Text(usuario.nome)),
          DataCell(Text(usuario.email)),
          DataCell(
            Text(usuario.criadoEm == null ? '—' : dataBr(usuario.criadoEm!)),
          ),
          DataCell(SituacaoChip(usuario.situacao)),
          DataCell(
            Align(
              alignment: Alignment.centerRight,
              child: AcoesLinha(
                ativo: usuario.situacao.ativa,
                onEditar: () =>
                    _abrirFormulario(context, ref, usuario: usuario),
                onAlternar: () => _alternarSituacao(context, ref, usuario),
              ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(usuarioListProvider);
    final controlador = ref.read(usuarioListProvider.notifier);
    final filtro = controlador.filtro;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuários'),
        actions: [
          FilledButton.icon(
            onPressed: () => _abrirFormulario(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Novo usuário'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UsuarioFiltroBar(filtro: filtro, onAplicar: controlador.aplicar),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lista.isLoading && lista.hasValue)
                    const LinearProgressIndicator(),
                  switch (lista) {
                    AsyncValue(hasValue: true, :final value?) =>
                      value.vazia
                          ? _Vazio(
                              filtro.ativo
                                  ? 'Nenhum usuário encontrado para os filtros.'
                                  : 'Nenhum usuário encontrado.',
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TabelaDados(
                                  colunas: _colunas,
                                  linhas: [
                                    for (final usuario in value.conteudo)
                                      _linha(context, ref, usuario),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: PaginacaoBar(
                                    pagina: value,
                                    onMudar: controlador.irParaPagina,
                                  ),
                                ),
                              ],
                            ),
                    AsyncValue(hasError: true, :final error?) => Padding(
                      padding: const EdgeInsets.all(24),
                      child: ErroView(
                        mensagem: mensagemDeErro(error),
                        onTentarNovamente: controlador.recarregar,
                      ),
                    ),
                    _ => const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  const new(this.mensagem);

  final String mensagem;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 160, child: Center(child: Text(mensagem)));
}
