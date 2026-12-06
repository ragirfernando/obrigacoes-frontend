import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/core/utils/validadores.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/status_chip.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';
import 'package:obrigacoes_frontend/shared/widgets/campo_busca.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/formulario_dialog.dart';
import 'package:obrigacoes_frontend/shared/widgets/periodo_field.dart';

const erroVencimentoAnterior =
    'A data de vencimento não pode ser anterior a hoje';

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
  late OpcaoBusca? _empresa = switch (widget.obrigacao?.empresa) {
    final e? => OpcaoBusca(id: e.id, rotulo: e.razaoSocial),
    _ => null,
  };
  late OpcaoBusca? _responsavel = switch (widget.obrigacao?.responsavel) {
    final u? => OpcaoBusca(id: u.id, rotulo: u.nome),
    _ => null,
  };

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
    // Na edição, manter o vencimento atual é permitido mesmo que ele já tenha
    // passado: assim uma obrigação vencida pode ter os outros dados corrigidos.
    final vencimentoAlterado =
        !_edicao || _vencimento != widget.obrigacao!.dataVencimento;
    setState(
      () => _erroVencimento = _vencimento == null
          ? 'A data de vencimento é obrigatória'
          : vencimentoAlterado && anteriorAHoje(_vencimento!)
          ? erroVencimentoAnterior
          : null,
    );
    if (!valido || _erroVencimento != null) return;

    final dados = ObrigacaoForm(
      titulo: _titulo.text.trim(),
      descricao: _descricao.text.trim(),
      dataVencimento: _vencimento!,
      empresaId: _empresa!.id,
      responsavelId: _responsavel!.id,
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

  Future<List<OpcaoBusca>> _buscarEmpresas(String termo) async {
    final empresas = await ref
        .read(empresaRepositoryProvider)
        .buscarOpcoes(termo, apenasAtivos: true);
    return [
      for (final e in empresas) OpcaoBusca(id: e.id, rotulo: e.razaoSocial),
    ];
  }

  Future<List<OpcaoBusca>> _buscarResponsaveis(String termo) async {
    final usuarios = await ref
        .read(usuarioRepositoryProvider)
        .buscarOpcoes(termo, apenasAtivos: true);
    return [for (final u in usuarios) OpcaoBusca(id: u.id, rotulo: u.nome)];
  }

  @override
  Widget build(BuildContext context) {
    final atual = widget.obrigacao;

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
            CampoBusca(
              rotulo: 'Empresa *',
              selecionado: _empresa,
              buscar: _buscarEmpresas,
              habilitado: !_salvando,
              onChanged: (v) {
                _limparErroApi('empresaId');
                _empresa = v;
              },
              validator: (v) =>
                  _errosApi['empresaId'] ??
                  (v == null ? 'A empresa é obrigatória' : null),
            ),
            const SizedBox(height: 16),
            CampoBusca(
              rotulo: 'Responsável *',
              selecionado: _responsavel,
              buscar: _buscarResponsaveis,
              habilitado: !_salvando,
              onChanged: (v) {
                _limparErroApi('responsavelId');
                _responsavel = v;
              },
              validator: (v) =>
                  _errosApi['responsavelId'] ??
                  (v == null ? 'O responsável é obrigatório' : null),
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
                  primeiraData: hoje(),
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
