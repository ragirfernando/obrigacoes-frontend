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
  late final _descricao = TextEditingController(text: widget.filtro.descricao);
  late DateTime? _vencimentoDe = widget.filtro.vencimentoDe;
  late DateTime? _vencimentoAte = widget.filtro.vencimentoAte;
  late DateTime? _cadastroDe = widget.filtro.criadoEmDe;
  late DateTime? _cadastroAte = widget.filtro.criadoEmAte;

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  ObrigacaoFiltro _montar() => ObrigacaoFiltro(
    titulo: _titulo.text.trim(),
    descricao: _descricao.text.trim(),
    status: _status,
    empresaId: _empresaId,
    responsavelId: _responsavelId,
    vencimentoDe: _vencimentoDe,
    vencimentoAte: _vencimentoAte,
    criadoEmDe: _cadastroDe,
    criadoEmAte: _cadastroAte,
  );

  void _aplicar() {
    final filtro = _montar();
    if (filtro.periodoInvalido) return;
    widget.onAplicar(filtro);
  }

  void _limpar() {
    _titulo.clear();
    _descricao.clear();
    setState(() {
      _status = null;
      _empresaId = null;
      _responsavelId = null;
      _vencimentoDe = null;
      _vencimentoAte = null;
      _cadastroDe = null;
      _cadastroAte = null;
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
        TextField(
          controller: _descricao,
          onSubmitted: (_) => _aplicar(),
          decoration: const InputDecoration(
            labelText: 'Descrição',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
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
          valor: _vencimentoDe,
          onChanged: (valor) => setState(() => _vencimentoDe = valor),
        ),
        CampoData(
          rotulo: 'Vencimento até',
          valor: _vencimentoAte,
          onChanged: (valor) => setState(() => _vencimentoAte = valor),
          erro: periodoInvertido(_vencimentoDe, _vencimentoAte)
              ? erroPeriodoInvertido
              : null,
        ),
        CampoData(
          rotulo: 'Cadastro de',
          valor: _cadastroDe,
          onChanged: (valor) => setState(() => _cadastroDe = valor),
        ),
        CampoData(
          rotulo: 'Cadastro até',
          valor: _cadastroAte,
          onChanged: (valor) => setState(() => _cadastroAte = valor),
          erro: periodoInvertido(_cadastroDe, _cadastroAte)
              ? erroPeriodoInvertido
              : null,
        ),
      ],
    );
  }
}
