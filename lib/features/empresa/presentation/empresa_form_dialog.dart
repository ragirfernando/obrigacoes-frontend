import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/core/utils/cnpj.dart';
import 'package:obrigacoes_frontend/core/utils/validadores.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';
import 'package:obrigacoes_frontend/shared/widgets/formulario_dialog.dart';
import 'package:obrigacoes_frontend/shared/widgets/situacao_chip.dart';

Future<bool> abrirEmpresaForm(BuildContext context, {Empresa? empresa}) async {
  final salvo = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => EmpresaFormDialog(empresa: empresa),
  );
  return salvo ?? false;
}

class EmpresaFormDialog extends ConsumerStatefulWidget {
  const new({this.empresa, super.key});

  final Empresa? empresa;

  @override
  ConsumerState<EmpresaFormDialog> createState() => _EmpresaFormDialogState();
}

class _EmpresaFormDialogState extends ConsumerState<EmpresaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _razaoSocial = TextEditingController(
    text: widget.empresa?.razaoSocial,
  );
  late final _cnpj = TextEditingController(
    text: widget.empresa == null ? null : formatarCnpj(widget.empresa!.cnpj),
  );
  late final _email = TextEditingController(text: widget.empresa?.email);

  Map<String, String> _errosApi = {};
  String? _erro;
  bool _salvando = false;

  bool get _edicao => widget.empresa != null;

  @override
  void dispose() {
    _razaoSocial.dispose();
    _cnpj.dispose();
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

    final dados = EmpresaForm(
      razaoSocial: _razaoSocial.text.trim(),
      cnpj: somenteDigitosCnpj(_cnpj.text),
      email: _email.text.trim(),
    );
    final repositorio = ref.read(empresaRepositoryProvider);

    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      if (_edicao) {
        await repositorio.atualizar(widget.empresa!.id, dados);
      } else {
        await repositorio.cadastrar(dados);
      }
      if (!mounted) return;
      mostrarSucesso(
        context,
        _edicao ? 'Empresa atualizada.' : 'Empresa cadastrada.',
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
      titulo: _edicao ? 'Editar empresa' : 'Nova empresa',
      icone: Icons.business_outlined,
      salvando: _salvando,
      erro: _erro,
      onSalvar: _salvar,
      extraCabecalho: _edicao ? SituacaoChip(widget.empresa!.situacao) : null,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _razaoSocial,
              enabled: !_salvando,
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Razão social *'),
              textInputAction: TextInputAction.next,
              onChanged: (_) => _limparErroApi('razaoSocial'),
              validator: _validador('razaoSocial', [
                (v) => Validadores.obrigatorio(
                  v,
                  mensagem: 'A razão social é obrigatória',
                ),
                (v) => Validadores.tamanhoMaximo(
                  v,
                  maximo: 150,
                  campo: 'A razão social',
                ),
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cnpj,
              enabled: !_salvando,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'CNPJ *',
                hintText: '00.000.000/0000-00',
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d./-]')),
                CnpjInputFormatter(),
              ],
              onChanged: (_) => _limparErroApi('cnpj'),
              validator: _validador('cnpj', [
                (v) => Validadores.obrigatorio(
                  v,
                  mensagem: 'O CNPJ é obrigatório',
                ),
                Validadores.cnpj,
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              enabled: !_salvando,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'E-mail'),
              keyboardType: TextInputType.emailAddress,
              onFieldSubmitted: (_) => _salvar(),
              onChanged: (_) => _limparErroApi('email'),
              validator: _validador('email', [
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
