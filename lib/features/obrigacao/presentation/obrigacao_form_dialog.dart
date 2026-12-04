import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/validadores.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_providers.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/status_chip.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/formulario_dialog.dart';
import 'package:obrigacoes_frontend/shared/widgets/periodo_field.dart';

Future<bool> abrirObrigacaoForm(
  BuildContext context, {
  Obrigacao? obrigacao,
}) async {
  final salvo = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ObrigacaoFormDialog(obrigacao: obrigacao),
  );
  return salvo ?? false;
}

class ObrigacaoFormDialog extends ConsumerStatefulWidget {
  const new({this.obrigacao, super.key});

  final Obrigacao? obrigacao;

  @override
  ConsumerState<ObrigacaoFormDialog> createState() =>
      _ObrigacaoFormDialogState();
}

class _ObrigacaoFormDialogState extends ConsumerState<ObrigacaoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.obrigacao?.titulo);
  late final _descricao = TextEditingController(
    text: widget.obrigacao?.descricao,
  );
  late DateTime? _vencimento = widget.obrigacao?.dataVencimento;
  late int? _empresaId = widget.obrigacao?.empresa.id;
  late int? _responsavelId = widget.obrigacao?.responsavel.id;

  Map<String, String> _errosApi = {};
  String? _erro;
  String? _erroVencimento;
  bool _salvando = false;

  bool get _edicao => widget.obrigacao != null;

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  String? Function(String?) _validador(
    String campo,
    List<String? Function(String?)> regras,
  ) =>
      (valor) => _errosApi[campo] ?? Validadores.combinar(regras)(valor);

  void _limparErroApi(String campo) {
    if (_errosApi.containsKey(campo)) {
      setState(() => _errosApi = {..._errosApi}..remove(campo));
    }
  }

  Future<void> _salvar() async {
    _errosApi = {};
    final valido = _formKey.currentState!.validate();
    setState(
      () => _erroVencimento = _vencimento == null
          ? 'A data de vencimento é obrigatória'
          : null,
    );
    if (!valido || _vencimento == null) return;

    final dados = ObrigacaoForm(
      titulo: _titulo.text.trim(),
      descricao: _descricao.text.trim(),
      dataVencimento: _vencimento!,
      empresaId: _empresaId!,
      responsavelId: _responsavelId!,
    );
    final repositorio = ref.read(obrigacaoRepositoryProvider);

    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      if (_edicao) {
        await repositorio.atualizar(widget.obrigacao!.id, dados);
      } else {
        await repositorio.cadastrar(dados);
      }
      if (!mounted) return;
      mostrarSucesso(
        context,
        _edicao ? 'Obrigação atualizada.' : 'Obrigação cadastrada.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (erro) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _errosApi = erro.errosCampos;
        _erro = erro.mensagem;
        _erroVencimento = erro.errosCampos['dataVencimento'];
      });
      _formKey.currentState!.validate();
    }
  }

  /// Opções ativas; na edição mantém o vínculo atual mesmo se já inativo,
  /// para o campo continuar preenchido (o backend recusa ao salvar).
  List<DropdownMenuItem<int>> _itens(
    List<(int, String)> ativos,
    (int, String)? atual,
  ) {
    final todos = [...ativos];
    if (atual != null && !todos.any((o) => o.$1 == atual.$1)) {
      todos.add((atual.$1, '${atual.$2} (inativo)'));
    }
    return [
      for (final (id, texto) in todos)
        DropdownMenuItem(
          value: id,
          child: Text(texto, overflow: TextOverflow.ellipsis),
        ),
    ];
  }

  Widget _seletor({
    required String rotulo,
    required String campoApi,
    required int? valor,
    required List<DropdownMenuItem<int>> itens,
    required bool carregando,
    required ValueChanged<int?> onChanged,
    required String mensagemObrigatorio,
  }) {
    return DropdownButtonFormField<int>(
      key: ValueKey((rotulo, itens.length)),
      initialValue: itens.any((i) => i.value == valor) ? valor : null,
      isExpanded: true,
      items: itens,
      onChanged: _salvando || carregando
          ? null
          : (novo) {
              _limparErroApi(campoApi);
              onChanged(novo);
            },
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: '$rotulo *',
        hintText: carregando ? 'Carregando…' : null,
      ),
      validator: (v) =>
          _errosApi[campoApi] ?? (v == null ? mensagemObrigatorio : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final empresas = ref.watch(empresasOpcoesProvider(true));
    final usuarios = ref.watch(usuariosOpcoesProvider(true));
    final atual = widget.obrigacao;

    final itensEmpresa = _itens([
      for (final e in empresas.value ?? const <Empresa>[])
        (e.id, e.razaoSocial),
    ], atual == null ? null : (atual.empresa.id, atual.empresa.razaoSocial));
    final itensResponsavel = _itens([
      for (final u in usuarios.value ?? const <Usuario>[]) (u.id, u.nome),
    ], atual == null ? null : (atual.responsavel.id, atual.responsavel.nome));

    return FormularioDialog(
      titulo: _edicao ? 'Editar obrigação' : 'Nova obrigação',
      icone: Icons.assignment_outlined,
      salvando: _salvando,
      erro: _erro,
      onSalvar: _salvar,
      extraCabecalho: _edicao ? StatusChip(atual!.status) : null,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titulo,
              enabled: !_salvando,
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Título *'),
              textInputAction: TextInputAction.next,
              onChanged: (_) => _limparErroApi('titulo'),
              validator: _validador('titulo', [
                (v) => Validadores.obrigatorio(
                  v,
                  mensagem: 'O título é obrigatório',
                ),
                (v) => Validadores.tamanhoMaximo(
                  v,
                  maximo: 150,
                  campo: 'O título',
                ),
              ]),
            ),
            const SizedBox(height: 16),
            _seletor(
              rotulo: 'Empresa',
              campoApi: 'empresaId',
              valor: _empresaId,
              itens: itensEmpresa,
              carregando: empresas.isLoading && !empresas.hasValue,
              onChanged: (v) => _empresaId = v,
              mensagemObrigatorio: 'A empresa é obrigatória',
            ),
            const SizedBox(height: 16),
            _seletor(
              rotulo: 'Responsável',
              campoApi: 'responsavelId',
              valor: _responsavelId,
              itens: itensResponsavel,
              carregando: usuarios.isLoading && !usuarios.hasValue,
              onChanged: (v) => _responsavelId = v,
              mensagemObrigatorio: 'O responsável é obrigatório',
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 260,
                child: CampoData(
                  rotulo: 'Vencimento *',
                  valor: _vencimento,
                  erro: _erroVencimento,
                  onChanged: _salvando
                      ? (_) {}
                      : (valor) => setState(() {
                          _vencimento = valor;
                          _erroVencimento = null;
                        }),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricao,
              enabled: !_salvando,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Descrição'),
              minLines: 3,
              maxLines: 6,
              onChanged: (_) => _limparErroApi('descricao'),
              validator: _validador('descricao', [
                (v) => Validadores.tamanhoMaximo(
                  v,
                  maximo: 5000,
                  campo: 'A descrição',
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
