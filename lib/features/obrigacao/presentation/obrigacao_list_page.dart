import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_acoes.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_filtro_bar.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_form_dialog.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_list_controller.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/status_chip.dart';
import 'package:obrigacoes_frontend/shared/widgets/erro_view.dart';
import 'package:obrigacoes_frontend/shared/widgets/paginacao_bar.dart';
import 'package:obrigacoes_frontend/shared/widgets/tabela_dados.dart';

class ObrigacaoListPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ObrigacaoListPage> createState() => _ObrigacaoListPageState();
}

class _ObrigacaoListPageState extends ConsumerState<ObrigacaoListPage> {
  @override
  void initState() {
    super.initState();
    // O provider guarda a última carga entre as navegações. Ao voltar para a
    // tela, busca de novo mantendo filtro e página. Na primeira entrada o
    // build() do controller já está buscando, então não repete a chamada.
    if (ref.read(obrigacaoListProvider).hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(ref.read(obrigacaoListProvider.notifier).recarregar());
      });
    }
  }

  static const _colunas = [
    DataColumn(label: Text('Título')),
    DataColumn(label: Text('Empresa')),
    DataColumn(label: Text('Responsável')),
    DataColumn(label: Text('Vencimento')),
    DataColumn(label: Text('Status')),
    DataColumn(
      label: Text('Ações'),
      headingRowAlignment: MainAxisAlignment.end,
    ),
  ];

  Future<void> _abrirFormulario(
    BuildContext context,
    WidgetRef ref, {
    Obrigacao? obrigacao,
  }) async {
    final salvo = await abrirObrigacaoForm(context, obrigacao: obrigacao);
    if (salvo) await ref.read(obrigacaoListProvider.notifier).recarregar();
  }

  Future<void> _avancar(
    BuildContext context,
    WidgetRef ref,
    Obrigacao obrigacao,
  ) async {
    if (await avancarStatus(context, ref, obrigacao)) {
      await ref.read(obrigacaoListProvider.notifier).recarregar();
    }
  }

  DataRow _linha(BuildContext context, WidgetRef ref, Obrigacao obrigacao) {
    final proximo = obrigacao.status.proximo;
    void abrirDetalhe() => context.go('/obrigacoes/${obrigacao.id}');
    return DataRow(
      cells: [
        DataCell(Text(obrigacao.titulo), onTap: abrirDetalhe),
        DataCell(Text(obrigacao.empresa.razaoSocial)),
        DataCell(Text(obrigacao.responsavel.nome)),
        DataCell(Text(dataBr(obrigacao.dataVencimento))),
        DataCell(StatusChip(obrigacao.status)),
        DataCell(
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BotaoAcao(
                  tooltip: 'Detalhes',
                  icone: Icons.visibility_outlined,
                  cor: AppCores.marinho,
                  onPressed: abrirDetalhe,
                ),
                const SizedBox(width: 8),
                BotaoAcao(
                  tooltip: 'Editar',
                  icone: Icons.edit_outlined,
                  cor: AppCores.marinho,
                  onPressed: obrigacao.status.finalizada
                      ? null
                      : () => _abrirFormulario(
                          context,
                          ref,
                          obrigacao: obrigacao,
                        ),
                ),
                const SizedBox(width: 8),
                BotaoAcao(
                  tooltip: proximo == null
                      ? 'Obrigação concluída'
                      : 'Avançar para ${proximo.rotulo}',
                  icone: Icons.arrow_forward,
                  cor: Colors.green.shade800,
                  onPressed: proximo == null
                      ? null
                      : () => _avancar(context, ref, obrigacao),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(obrigacaoListProvider);
    final controlador = ref.read(obrigacaoListProvider.notifier);
    final filtro = controlador.filtro;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Obrigações'),
        actions: [
          FilledButton.icon(
            onPressed: () => _abrirFormulario(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Nova obrigação'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ObrigacaoFiltroBar(filtro: filtro, onAplicar: controlador.aplicar),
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
                                  ? 'Nenhuma obrigação encontrada '
                                        'para os filtros.'
                                  : 'Nenhuma obrigação encontrada.',
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TabelaDados(
                                  colunas: _colunas,
                                  linhas: [
                                    for (final obrigacao in value.conteudo)
                                      _linha(context, ref, obrigacao),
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
