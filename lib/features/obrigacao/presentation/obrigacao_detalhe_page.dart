import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/historico_status.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_acoes.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_form_dialog.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_list_controller.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_providers.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/status_chip.dart';
import 'package:obrigacoes_frontend/shared/widgets/erro_view.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/tabela_dados.dart';

class ObrigacaoDetalhePage extends ConsumerWidget {
  const new({required this.id, super.key});

  final int id;

  Future<void> _atualizar(WidgetRef ref) {
    ref
      ..invalidate(obrigacaoProvider(id))
      ..invalidate(historicoProvider(id));
    return ref.read(obrigacaoListProvider.notifier).recarregar();
  }

  Future<void> _editar(
    BuildContext context,
    WidgetRef ref,
    Obrigacao obrigacao,
  ) async {
    if (await abrirObrigacaoForm(context, obrigacao: obrigacao)) {
      await _atualizar(ref);
    }
  }

  Future<void> _avancar(
    BuildContext context,
    WidgetRef ref,
    Obrigacao obrigacao,
  ) async {
    if (await avancarStatus(context, ref, obrigacao)) await _atualizar(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final obrigacao = ref.watch(obrigacaoProvider(id));
    // Sem o histórico (carregando ou com erro) o fluxo aparece sem as datas.
    final datas = datasPorEtapa(
      ref.watch(historicoProvider(id)).value ?? const [],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/obrigacoes'),
        ),
        title: const Text('Detalhes da obrigação'),
      ),
      body: switch (obrigacao) {
        AsyncValue(hasValue: true, :final value?) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DadosCard(
                obrigacao: value,
                datas: datas,
                onEditar: () => _editar(context, ref, value),
                onAvancar: () => _avancar(context, ref, value),
              ),
              const SizedBox(height: 16),
              _AnexosCard(obrigacaoId: id, editavel: !value.status.finalizada),
            ],
          ),
        ),
        AsyncValue(hasError: true, :final error?) => Center(
          child: ErroView(
            mensagem: mensagemDeErro(error),
            onTentarNovamente: () => ref.invalidate(obrigacaoProvider(id)),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _DadosCard extends StatelessWidget {
  const new({
    required this.obrigacao,
    required this.datas,
    required this.onEditar,
    required this.onAvancar,
  });

  final Obrigacao obrigacao;
  final Map<StatusObrigacao, DateTime> datas;
  final VoidCallback onEditar;
  final VoidCallback onAvancar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final proximo = obrigacao.status.proximo;
    final descricao = obrigacao.descricao;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  obrigacao.titulo,
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppCores.marinhoEscuro,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: obrigacao.status.finalizada ? null : onEditar,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Editar'),
                    ),
                    FilledButton.icon(
                      onPressed: proximo == null ? null : onAvancar,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(
                        proximo == null
                            ? 'Obrigação concluída'
                            : 'Avançar para ${proximo.rotulo}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Fluxo(obrigacao.status, datas),
            const SizedBox(height: 20),
            Wrap(
              spacing: 32,
              runSpacing: 16,
              children: [
                _Info('Empresa', obrigacao.empresa.razaoSocial),
                _Info('Responsável', obrigacao.responsavel.nome),
                _Info('Vencimento', dataBr(obrigacao.dataVencimento)),
                _Info(
                  'Cadastro',
                  obrigacao.criadoEm == null
                      ? '—'
                      : dataBr(obrigacao.criadoEm!),
                ),
                _Info(
                  'Última atualização',
                  obrigacao.atualizadoEm == null
                      ? '—'
                      : dataBr(obrigacao.atualizadoEm!),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Info(
              'Descrição',
              descricao == null || descricao.isEmpty
                  ? 'Sem descrição.'
                  : descricao,
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const new(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rotulo,
          style: tema.textTheme.labelMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(valor, style: tema.textTheme.bodyLarge),
      ],
    );
  }
}

class _Fluxo extends StatelessWidget {
  const new(this.atual, this.datas);

  final StatusObrigacao atual;
  final Map<StatusObrigacao, DateTime> datas;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final status in StatusObrigacao.values) ...[
          _Passo(status: status, atual: atual, data: datas[status]),
          if (status != StatusObrigacao.values.last) const _Seta(),
        ],
      ],
    );
  }
}

/// Texto invisível ocupa a linha da data quando ela não existe (e na seta),
/// para todas as etapas terem a mesma altura.
TextStyle? _estiloData(BuildContext context) {
  final tema = Theme.of(context);
  return tema.textTheme.labelSmall?.copyWith(
    color: tema.colorScheme.onSurfaceVariant,
  );
}

/// A seta tem a mesma estrutura da etapa (ícone + linha reservada da data):
/// como o [Wrap] centraliza os itens, o ícone cai no centro do chip.
class _Seta extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.chevron_right, size: 18),
        const SizedBox(height: 2),
        Text(' ', style: _estiloData(context)),
      ],
    );
  }
}

class _Passo extends StatelessWidget {
  const new({required this.status, required this.atual, this.data});

  final StatusObrigacao status;
  final StatusObrigacao atual;

  /// Quando a etapa foi alcançada; nulo nas etapas futuras ou sem histórico.
  final DateTime? data;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme.onSurfaceVariant;
    final feito = status.index < atual.index;
    final chip = status == atual
        ? StatusChip(status)
        : Chip(
            avatar: Icon(feito ? Icons.check : Icons.circle_outlined, size: 16),
            label: Text(status.rotulo),
            labelStyle: TextStyle(color: cor),
            side: const BorderSide(color: AppCores.borda),
            backgroundColor: Colors.transparent,
            visualDensity: VisualDensity.compact,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip,
        const SizedBox(height: 2),
        Text(
          data == null ? ' ' : dataHoraBr(data!),
          style: _estiloData(context),
        ),
      ],
    );
  }
}

class _AnexosCard extends ConsumerStatefulWidget {
  const new({required this.obrigacaoId, required this.editavel});

  final int obrigacaoId;

  /// Obrigação concluída é imutável: os anexos ficam preservados e o backend
  /// recusa envio e exclusão (422), então os botões já nascem desabilitados.
  final bool editavel;

  @override
  ConsumerState<_AnexosCard> createState() => _AnexosCardState();
}

class _AnexosCardState extends ConsumerState<_AnexosCard> {
  static const _colunas = [
    DataColumn(label: Text('Arquivo')),
    DataColumn(label: Text('Tipo')),
    DataColumn(label: Text('Tamanho')),
    DataColumn(label: Text('Enviado em')),
    DataColumn(
      label: Text('Ações'),
      headingRowAlignment: MainAxisAlignment.end,
    ),
  ];

  bool _enviando = false;

  Future<void> _enviar() async {
    final arquivos = await ref.read(seletorArquivosProvider)();
    if (arquivos.isEmpty || !mounted) return;

    setState(() => _enviando = true);
    final repositorio = ref.read(anexoRepositoryProvider);
    var enviados = 0;
    String? falha;
    for (final arquivo in arquivos) {
      try {
        await repositorio.enviar(
          widget.obrigacaoId,
          arquivo.nome,
          arquivo.bytes,
        );
        enviados++;
      } on ApiException catch (erro) {
        falha = '${arquivo.nome}: ${erro.mensagem}';
        break;
      }
    }
    ref.invalidate(anexosProvider(widget.obrigacaoId));
    if (!mounted) return;
    setState(() => _enviando = false);
    if (falha != null) mostrarErro(context, falha);
    if (enviados > 0) {
      mostrarSucesso(
        context,
        enviados == 1 ? 'Arquivo enviado.' : '$enviados arquivos enviados.',
      );
    }
  }

  void _baixar(Anexo anexo) {
    final url = ref.read(anexoRepositoryProvider).urlDownload(anexo);
    ref.read(baixarArquivoProvider)(url);
  }

  Future<void> _excluir(Anexo anexo) async {
    final confirmado = await confirmar(
      context,
      titulo: 'Excluir anexo',
      mensagem:
          '"${anexo.nomeOriginal}" será excluído e não poderá ser '
          'recuperado.',
      confirmar: 'Excluir',
    );
    if (!confirmado || !mounted) return;

    String? falha;
    try {
      await ref
          .read(anexoRepositoryProvider)
          .excluir(widget.obrigacaoId, anexo.id);
    } on ApiException catch (erro) {
      falha = erro.mensagem;
    }
    // Recarrega nos dois casos: se o anexo já não existia (404), a lista
    // desatualizada se corrige sozinha.
    ref.invalidate(anexosProvider(widget.obrigacaoId));
    if (!mounted) return;
    if (falha == null) {
      mostrarSucesso(context, 'Anexo excluído.');
    } else {
      mostrarErro(context, falha);
    }
  }

  DataRow _linha(Anexo anexo) => DataRow(
    cells: [
      DataCell(Text(anexo.nomeOriginal)),
      DataCell(Text(anexo.contentType.isEmpty ? '—' : anexo.contentType)),
      DataCell(Text(anexo.tamanhoFormatado)),
      DataCell(Text(anexo.criadoEm == null ? '—' : dataBr(anexo.criadoEm!))),
      DataCell(
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BotaoAcao(
                tooltip: 'Baixar ${anexo.nomeOriginal}',
                icone: Icons.download_outlined,
                cor: AppCores.marinho,
                onPressed: () => _baixar(anexo),
              ),
              const SizedBox(width: 8),
              BotaoAcao(
                tooltip: widget.editavel
                    ? 'Excluir ${anexo.nomeOriginal}'
                    : 'Obrigação concluída: anexos não podem ser excluídos',
                icone: Icons.delete_outline,
                cor: Theme.of(context).colorScheme.error,
                onPressed: widget.editavel ? () => _excluir(anexo) : null,
              ),
            ],
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final anexos = ref.watch(anexosProvider(widget.obrigacaoId));
    final tema = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    anexos.hasValue
                        ? 'Anexos (${anexos.value!.length})'
                        : 'Anexos',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppCores.marinhoEscuro,
                    ),
                  ),
                ),
                Tooltip(
                  message: widget.editavel
                      ? ''
                      : 'Obrigação concluída: não é possível enviar anexos',
                  child: FilledButton.icon(
                    onPressed: _enviando || !widget.editavel ? null : _enviar,
                    icon: _enviando
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file),
                    label: Text(_enviando ? 'Enviando…' : 'Enviar arquivo'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          switch (anexos) {
            AsyncValue(hasValue: true, :final value?) =>
              value.isEmpty
                  ? const SizedBox(
                      height: 120,
                      child: Center(child: Text('Nenhum anexo enviado.')),
                    )
                  : TabelaDados(
                      colunas: _colunas,
                      linhas: [for (final anexo in value) _linha(anexo)],
                    ),
            AsyncValue(hasError: true, :final error?) => Padding(
              padding: const EdgeInsets.all(24),
              child: ErroView(
                mensagem: mensagemDeErro(error),
                onTentarNovamente: () =>
                    ref.invalidate(anexosProvider(widget.obrigacaoId)),
              ),
            ),
            _ => const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}
