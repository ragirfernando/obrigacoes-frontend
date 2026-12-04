import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/presentation/obrigacao_providers.dart';
import 'package:obrigacoes_frontend/shared/widgets/filtro_painel.dart';
import 'package:obrigacoes_frontend/shared/widgets/periodo_field.dart';

class ObrigacaoFiltroBar extends ConsumerStatefulWidget {
  const new({required this.filtro, required this.onAplicar, super.key});

  final ObrigacaoFiltro filtro;
  final ValueChanged<ObrigacaoFiltro> onAplicar;

  @override
  ConsumerState<ObrigacaoFiltroBar> createState() => _ObrigacaoFiltroBarState();
}

class _ObrigacaoFiltroBarState extends ConsumerState<ObrigacaoFiltroBar> {
  late final _titulo = TextEditingController(text: widget.filtro.titulo);
  late StatusObrigacao? _status = widget.filtro.status;
  late int? _empresaId = widget.filtro.empresaId;
  late int? _responsavelId = widget.filtro.responsavelId;
  late DateTime? _de = widget.filtro.vencimentoDe;
  late DateTime? _ate = widget.filtro.vencimentoAte;

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  ObrigacaoFiltro _montar() => ObrigacaoFiltro(
    titulo: _titulo.text.trim(),
    status: _status,
    empresaId: _empresaId,
    responsavelId: _responsavelId,
    vencimentoDe: _de,
    vencimentoAte: _ate,
  );

  void _aplicar() {
    final filtro = _montar();
    if (filtro.periodoInvalido) return;
    widget.onAplicar(filtro);
  }

  void _limpar() {
    _titulo.clear();
    setState(() {
      _status = null;
      _empresaId = null;
      _responsavelId = null;
      _de = null;
      _ate = null;
    });
    widget.onAplicar(const ObrigacaoFiltro());
  }

  @override
  Widget build(BuildContext context) {
    final empresas = ref.watch(empresasOpcoesProvider(false)).value ?? const [];
    final usuarios = ref.watch(usuariosOpcoesProvider(false)).value ?? const [];

    return FiltroPainel(
      dica: 'Buscar por título',
      buscaController: _titulo,
      seletor: SelectFiltro<StatusObrigacao>(
        rotulo: 'Status',
        valor: _status,
        opcoes: [for (final s in StatusObrigacao.values) (s, s.rotulo)],
        onChanged: (valor) {
          setState(() => _status = valor);
          _aplicar();
        },
      ),
      onBuscar: _aplicar,
      onAplicar: _aplicar,
      onLimpar: _limpar,
      campos: [
        SelectFiltro<int>(
          rotulo: 'Empresa',
          valor: _empresaId,
          opcoes: [for (final e in empresas) (e.id, e.razaoSocial)],
          onChanged: (valor) => setState(() => _empresaId = valor),
        ),
        SelectFiltro<int>(
          rotulo: 'Responsável',
          valor: _responsavelId,
          opcoes: [for (final u in usuarios) (u.id, u.nome)],
          onChanged: (valor) => setState(() => _responsavelId = valor),
        ),
        CampoData(
          rotulo: 'Vencimento de',
          valor: _de,
          onChanged: (valor) => setState(() => _de = valor),
        ),
        CampoData(
          rotulo: 'Vencimento até',
          valor: _ate,
          onChanged: (valor) => setState(() => _ate = valor),
          erro: periodoInvertido(_de, _ate) ? erroPeriodoInvertido : null,
        ),
      ],
    );
  }
}
