import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';
import 'package:obrigacoes_frontend/shared/widgets/campo_busca.dart';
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
  // Muda a cada Limpar, para recriar os campos de busca (o texto digitado
  // fica no estado interno deles).
  int _geracao = 0;
  late EmpresaResumo? _empresa = widget.filtro.empresa;
  late ResponsavelResumo? _responsavel = widget.filtro.responsavel;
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
    empresa: _empresa,
    responsavel: _responsavel,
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
      _geracao++;
      _empresa = null;
      _responsavel = null;
      _vencimentoDe = null;
      _vencimentoAte = null;
      _cadastroDe = null;
      _cadastroAte = null;
    });
    widget.onAplicar(const ObrigacaoFiltro());
  }

  // No filtro, inativos também entram: é como se consulta o histórico de
  // quem foi desativado depois de receber obrigações.
  Future<List<OpcaoBusca>> _buscarEmpresas(String termo) async {
    final empresas = await ref
        .read(empresaRepositoryProvider)
        .buscarOpcoes(termo);
    return [
      for (final e in empresas)
        OpcaoBusca(id: e.id, rotulo: _comSituacao(e.razaoSocial, e.situacao)),
    ];
  }

  Future<List<OpcaoBusca>> _buscarResponsaveis(String termo) async {
    final usuarios = await ref
        .read(usuarioRepositoryProvider)
        .buscarOpcoes(termo);
    return [
      for (final u in usuarios)
        OpcaoBusca(id: u.id, rotulo: _comSituacao(u.nome, u.situacao)),
    ];
  }

  static String _comSituacao(String nome, Situacao situacao) =>
      situacao == Situacao.inativo ? '$nome (inativo)' : nome;

  @override
  Widget build(BuildContext context) {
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
        CampoBusca(
          key: ValueKey(('empresa', _geracao)),
          rotulo: 'Empresa',
          selecionado: _empresa == null
              ? null
              : OpcaoBusca(id: _empresa!.id, rotulo: _empresa!.razaoSocial),
          buscar: _buscarEmpresas,
          onChanged: (v) => _empresa = v == null
              ? null
              : EmpresaResumo(id: v.id, razaoSocial: v.rotulo),
        ),
        CampoBusca(
          key: ValueKey(('responsavel', _geracao)),
          rotulo: 'Responsável',
          selecionado: _responsavel == null
              ? null
              : OpcaoBusca(id: _responsavel!.id, rotulo: _responsavel!.nome),
          buscar: _buscarResponsaveis,
          onChanged: (v) => _responsavel = v == null
              ? null
              : ResponsavelResumo(id: v.id, nome: v.rotulo),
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
