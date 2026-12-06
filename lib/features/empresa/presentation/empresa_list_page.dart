import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/cnpj.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/presentation/empresa_filtro_bar.dart';
import 'package:obrigacoes_frontend/features/empresa/presentation/empresa_form_dialog.dart';
import 'package:obrigacoes_frontend/features/empresa/presentation/empresa_list_controller.dart';
import 'package:obrigacoes_frontend/shared/widgets/erro_view.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/paginacao_bar.dart';
import 'package:obrigacoes_frontend/shared/widgets/situacao_chip.dart';
import 'package:obrigacoes_frontend/shared/widgets/tabela_dados.dart';

class EmpresaListPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<EmpresaListPage> createState() => _EmpresaListPageState();
}

class _EmpresaListPageState extends ConsumerState<EmpresaListPage> {
  @override
  void initState() {
    super.initState();
    // O provider guarda a última carga entre as navegações. Ao voltar para a
    // tela, busca de novo mantendo filtro e página. Na primeira entrada o
    // build() do controller já está buscando, então não repete a chamada.
    if (ref.read(empresaListProvider).hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(ref.read(empresaListProvider.notifier).recarregar());
      });
    }
  }

  Future<void> _alternarSituacao(
    BuildContext context,
    WidgetRef ref,
    Empresa empresa,
  ) async {
    final inativando = empresa.situacao.ativa;
    final confirmado = await confirmar(
      context,
      titulo: inativando ? 'Inativar empresa' : 'Ativar empresa',
      mensagem: inativando
          ? '"${empresa.razaoSocial}" não poderá ser usada em novas '
                'atribuições, mas continuará disponível para consulta.'
          : '"${empresa.razaoSocial}" voltará a poder ser usada em novas '
                'atribuições.',
      confirmar: inativando ? 'Inativar' : 'Ativar',
    );
    if (!confirmado || !context.mounted) return;

    try {
      await ref.read(empresaListProvider.notifier).alternarSituacao(empresa);
      if (context.mounted) {
        mostrarSucesso(
          context,
          inativando ? 'Empresa inativada.' : 'Empresa ativada.',
        );
      }
    } on ApiException catch (erro) {
      if (context.mounted) mostrarErro(context, erro.mensagem);
    }
  }

  Future<void> _abrirFormulario(
    BuildContext context,
    WidgetRef ref, {
    Empresa? empresa,
  }) async {
    final salvo = await abrirEmpresaForm(context, empresa: empresa);
    if (salvo) {
      await ref.read(empresaListProvider.notifier).recarregar();
    }
  }

  static const _colunas = [
    DataColumn(label: Text('Razão social')),
    DataColumn(label: Text('CNPJ')),
    DataColumn(label: Text('E-mail')),
    DataColumn(label: Text('Cadastro')),
    DataColumn(label: Text('Situação')),
    DataColumn(
      label: Text('Ações'),
      headingRowAlignment: MainAxisAlignment.end,
    ),
  ];

  DataRow _linha(BuildContext context, WidgetRef ref, Empresa empresa) =>
      DataRow(
        cells: [
          DataCell(Text(empresa.razaoSocial)),
          DataCell(Text(formatarCnpj(empresa.cnpj))),
          DataCell(Text(empresa.email ?? '—')),
          DataCell(
            Text(empresa.criadoEm == null ? '—' : dataBr(empresa.criadoEm!)),
          ),
          DataCell(SituacaoChip(empresa.situacao)),
          DataCell(
            Align(
              alignment: Alignment.centerRight,
              child: AcoesLinha(
                ativo: empresa.situacao.ativa,
                onEditar: () =>
                    _abrirFormulario(context, ref, empresa: empresa),
                onAlternar: () => _alternarSituacao(context, ref, empresa),
              ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(empresaListProvider);
    final controlador = ref.read(empresaListProvider.notifier);
    final filtro = controlador.filtro;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Empresas'),
        actions: [
          FilledButton.icon(
            onPressed: () => _abrirFormulario(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Nova empresa'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmpresaFiltroBar(filtro: filtro, onAplicar: controlador.aplicar),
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
                                  ? 'Nenhuma empresa encontrada '
                                        'para os filtros.'
                                  : 'Nenhuma empresa encontrada.',
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TabelaDados(
                                  colunas: _colunas,
                                  linhas: [
                                    for (final empresa in value.conteudo)
                                      _linha(context, ref, empresa),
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
