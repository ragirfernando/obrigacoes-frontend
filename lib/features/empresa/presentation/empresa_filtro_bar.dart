import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/cnpj.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/shared/widgets/filtro_painel.dart';
import 'package:obrigacoes_frontend/shared/widgets/periodo_field.dart';

class EmpresaFiltroBar extends StatefulWidget {
  const new({required this.filtro, required this.onAplicar, super.key});

  final EmpresaFiltro filtro;
  final ValueChanged<EmpresaFiltro> onAplicar;

  @override
  State<EmpresaFiltroBar> createState() => _EmpresaFiltroBarState();
}

class _EmpresaFiltroBarState extends State<EmpresaFiltroBar> {
  late final _razaoSocial = TextEditingController(
    text: widget.filtro.razaoSocial,
  );
  late final _cnpj = TextEditingController(
    text: widget.filtro.cnpj.isEmpty ? '' : formatarCnpj(widget.filtro.cnpj),
  );
  late final _email = TextEditingController(text: widget.filtro.email);
  late Situacao? _situacao = widget.filtro.situacao;
  late DateTime? _de = widget.filtro.criadoEmDe;
  late DateTime? _ate = widget.filtro.criadoEmAte;

  @override
  void dispose() {
    _razaoSocial.dispose();
    _cnpj.dispose();
    _email.dispose();
    super.dispose();
  }

  EmpresaFiltro _montar() => EmpresaFiltro(
    razaoSocial: _razaoSocial.text.trim(),
    cnpj: _cnpj.text.trim(),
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
    _razaoSocial.clear();
    _cnpj.clear();
    _email.clear();
    setState(() {
      _situacao = null;
      _de = null;
      _ate = null;
    });
    widget.onAplicar(const EmpresaFiltro());
  }

  @override
  Widget build(BuildContext context) {
    return FiltroPainel(
      dica: 'Buscar por razão social',
      buscaController: _razaoSocial,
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
          controller: _cnpj,
          keyboardType: TextInputType.number,
          inputFormatters: [CnpjInputFormatter()],
          onSubmitted: (_) => _aplicar(),
          decoration: const InputDecoration(
            labelText: 'CNPJ',
            hintText: '00.000.000/0000-00',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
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
