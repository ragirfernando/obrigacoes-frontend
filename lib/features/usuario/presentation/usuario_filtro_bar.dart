import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/shared/widgets/filtro_painel.dart';
import 'package:obrigacoes_frontend/shared/widgets/periodo_field.dart';

class UsuarioFiltroBar extends StatefulWidget {
  const new({required this.filtro, required this.onAplicar, super.key});

  final UsuarioFiltro filtro;
  final ValueChanged<UsuarioFiltro> onAplicar;

  @override
  State<UsuarioFiltroBar> createState() => _UsuarioFiltroBarState();
}

class _UsuarioFiltroBarState extends State<UsuarioFiltroBar> {
  late final _nome = TextEditingController(text: widget.filtro.nome);
  late final _email = TextEditingController(text: widget.filtro.email);
  late Situacao? _situacao = widget.filtro.situacao;
  late DateTime? _de = widget.filtro.criadoEmDe;
  late DateTime? _ate = widget.filtro.criadoEmAte;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    super.dispose();
  }

  UsuarioFiltro _montar() => UsuarioFiltro(
    nome: _nome.text.trim(),
    email: _email.text.trim(),
    situacao: _situacao,
    criadoEmDe: _de,
    criadoEmAte: _ate,
  );

  void _aplicar() {
    final filtro = _montar();
    if (filtro.periodoInvalido) return;
    widget.onAplicar(filtro);
  }

  void _limpar() {
    _nome.clear();
    _email.clear();
    setState(() {
      _situacao = null;
      _de = null;
      _ate = null;
    });
    widget.onAplicar(const UsuarioFiltro());
  }

  @override
  Widget build(BuildContext context) {
    return FiltroPainel(
      dica: 'Buscar por nome',
      buscaController: _nome,
      seletor: SelectFiltro<Situacao>(
        rotulo: 'Situação',
        rotuloTodos: 'Todas',
        valor: _situacao,
        opcoes: [for (final s in Situacao.values) (s, s.rotulo)],
        onChanged: (valor) {
          setState(() => _situacao = valor);
          _aplicar();
        },
      ),
      onBuscar: _aplicar,
      onAplicar: _aplicar,
      onLimpar: _limpar,
      campos: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          onSubmitted: (_) => _aplicar(),
          decoration: const InputDecoration(
            labelText: 'E-mail',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        CampoData(
          rotulo: 'Cadastro de',
          valor: _de,
          onChanged: (valor) => setState(() => _de = valor),
        ),
        CampoData(
          rotulo: 'Cadastro até',
          valor: _ate,
          onChanged: (valor) => setState(() => _ate = valor),
          erro: periodoInvertido(_de, _ate) ? erroPeriodoInvertido : null,
        ),
      ],
    );
  }
}
