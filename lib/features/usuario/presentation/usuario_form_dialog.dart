import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/validadores.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/formulario_dialog.dart';
import 'package:obrigacoes_frontend/shared/widgets/situacao_chip.dart';

Future<bool> abrirUsuarioForm(BuildContext context, {Usuario? usuario}) async {
  final salvo = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => UsuarioFormDialog(usuario: usuario),
  );
  return salvo ?? false;
}

class UsuarioFormDialog extends ConsumerStatefulWidget {
  const new({this.usuario, super.key});

  final Usuario? usuario;

  @override
  ConsumerState<UsuarioFormDialog> createState() => _UsuarioFormDialogState();
}

class _UsuarioFormDialogState extends ConsumerState<UsuarioFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.usuario?.nome);
  late final _email = TextEditingController(text: widget.usuario?.email);

  Map<String, String> _errosApi = {};
  String? _erro;
  bool _salvando = false;

  bool get _edicao => widget.usuario != null;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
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
    if (!_formKey.currentState!.validate()) return;

    final dados = UsuarioForm(
      nome: _nome.text.trim(),
      email: _email.text.trim(),
    );
    final repositorio = ref.read(usuarioRepositoryProvider);

    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      if (_edicao) {
        await repositorio.atualizar(widget.usuario!.id, dados);
      } else {
        await repositorio.cadastrar(dados);
      }
      if (!mounted) return;
      mostrarSucesso(
        context,
        _edicao ? 'Usuário atualizado.' : 'Usuário cadastrado.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (erro) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _errosApi = erro.errosCampos;
        _erro = erro.mensagem;
      });
      _formKey.currentState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormularioDialog(
      titulo: _edicao ? 'Editar usuário' : 'Novo usuário',
      icone: Icons.person_outline,
      salvando: _salvando,
      erro: _erro,
      onSalvar: _salvar,
      extraCabecalho: _edicao ? SituacaoChip(widget.usuario!.situacao) : null,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nome,
              enabled: !_salvando,
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Nome *'),
              textInputAction: TextInputAction.next,
              onChanged: (_) => _limparErroApi('nome'),
              validator: _validador('nome', [
                (v) => Validadores.obrigatorio(
                  v,
                  mensagem: 'O nome é obrigatório',
                ),
                (v) =>
                    Validadores.tamanhoMaximo(v, maximo: 120, campo: 'O nome'),
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              enabled: !_salvando,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'E-mail *'),
              keyboardType: TextInputType.emailAddress,
              onFieldSubmitted: (_) => _salvar(),
              onChanged: (_) => _limparErroApi('email'),
              validator: _validador('email', [
                (v) => Validadores.obrigatorio(
                  v,
                  mensagem: 'O e-mail é obrigatório',
                ),
                Validadores.email,
                (v) => Validadores.tamanhoMaximo(
                  v,
                  maximo: 150,
                  campo: 'O e-mail',
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
