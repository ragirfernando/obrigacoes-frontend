import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';

/// Opção de um [CampoBusca]: o id que vai para a API e o texto mostrado.
@immutable
class OpcaoBusca {
  const new({required this.id, required this.rotulo});

  final int id;
  final String rotulo;

  @override
  bool operator ==(Object other) =>
      other is OpcaoBusca && other.id == id && other.rotulo == rotulo;

  @override
  int get hashCode => Object.hash(id, rotulo);
}

/// Campo de seleção com busca remota, no lugar de um select que carrega tudo.
///
/// Só consulta a API a partir de [minCaracteres] caracteres e espera o usuário
/// parar de digitar ([atraso]) para não fazer uma requisição por tecla. Editar
/// o texto depois de escolher uma opção desfaz a escolha, para que o campo
/// nunca mostre um nome que não corresponda ao id selecionado.
class CampoBusca extends StatefulWidget {
  const new({
    super.key,
    required this.rotulo,
    required this.buscar,
    required this.onChanged,
    this.selecionado,
    this.validator,
    this.habilitado = true,
    this.atraso = const Duration(milliseconds: 300),
  });

  static const minCaracteres = 2;

  final String rotulo;
  final Future<List<OpcaoBusca>> Function(String termo) buscar;
  final ValueChanged<OpcaoBusca?> onChanged;
  final OpcaoBusca? selecionado;
  final String? Function(OpcaoBusca? selecionada)? validator;
  final bool habilitado;
  final Duration atraso;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  late OpcaoBusca? _atual = widget.selecionado;
  int _consulta = 0;

  Future<Iterable<OpcaoBusca>> _opcoes(TextEditingValue valor) async {
    final termo = valor.text.trim();
    // Texto igual ao da opção escolhida: não há o que pesquisar.
    if (termo == _atual?.rotulo || termo.length < CampoBusca.minCaracteres) {
      _consulta++;
      return const [];
    }

    final minha = ++_consulta;
    await Future<void>.delayed(widget.atraso);
    if (minha != _consulta || !mounted) return const [];

    try {
      return await widget.buscar(termo);
    } on ApiException {
      // Falha na busca não trava a digitação: o usuário tenta de novo.
      return const [];
    }
  }

  void _editou(String texto) {
    if (_atual != null && texto != _atual!.rotulo) {
      _atual = null;
      widget.onChanged(null);
    }
  }

  void _escolheu(OpcaoBusca opcao) {
    _atual = opcao;
    widget.onChanged(opcao);
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<OpcaoBusca>(
      initialValue: TextEditingValue(text: _atual?.rotulo ?? ''),
      displayStringForOption: (opcao) => opcao.rotulo,
      optionsBuilder: _opcoes,
      onSelected: _escolheu,
      fieldViewBuilder: (context, controller, foco, aoEnviar) => TextFormField(
        controller: controller,
        focusNode: foco,
        enabled: widget.habilitado,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: widget.rotulo,
          hintText: 'Digite ao menos ${CampoBusca.minCaracteres} caracteres',
          suffixIcon: const Icon(Icons.search),
        ),
        onChanged: _editou,
        onFieldSubmitted: (_) => aoEnviar(),
        validator: (_) => widget.validator?.call(_atual),
      ),
    );
  }
}
