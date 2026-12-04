import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';

class _Destino {
  const new(this.rota, this.rotulo, this.icone);

  final String rota;
  final String rotulo;
  final IconData icone;
}

const _destinos = [
  _Destino('/obrigacoes', 'Obrigações', Icons.assignment_outlined),
  _Destino('/empresas', 'Empresas', Icons.business_outlined),
  _Destino('/usuarios', 'Usuários', Icons.people_outline),
];

class AppShell extends StatefulWidget {
  const new({required this.localizacao, required this.child, super.key});

  final String localizacao;
  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _recolhido = false;

  int get _indice {
    final indice = _destinos.indexWhere(
      (d) => widget.localizacao.startsWith(d.rota),
    );
    return indice < 0 ? 0 : indice;
  }

  void _ir(BuildContext context, int indice) =>
      context.go(_destinos[indice].rota);

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 720;
    if (largo) {
      return Scaffold(
        body: Row(
          children: [
            _MenuLateral(
              recolhido: _recolhido,
              selecionado: _indice,
              onAlternar: () => setState(() => _recolhido = !_recolhido),
              onSelecionar: (i) => _ir(context, i),
            ),
            Expanded(child: widget.child),
          ],
        ),
      );
    }
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => _ir(context, i),
        backgroundColor: AppCores.marinhoEscuro,
        indicatorColor: AppCores.laranja,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: estados.contains(WidgetState.selected)
                ? AppCores.laranja
                : Colors.white70,
          ),
        ),
        destinations: [
          for (final d in _destinos)
            NavigationDestination(
              icon: Icon(d.icone, color: Colors.white70),
              selectedIcon: Icon(d.icone, color: AppCores.marinhoEscuro),
              label: d.rotulo,
            ),
        ],
      ),
    );
  }
}

class _MenuLateral extends StatelessWidget {
  const new({
    required this.recolhido,
    required this.selecionado,
    required this.onAlternar,
    required this.onSelecionar,
  });

  static const _larguraExpandido = 240.0;
  static const _larguraRecolhido = 76.0;

  final bool recolhido;
  final int selecionado;
  final VoidCallback onAlternar;
  final ValueChanged<int> onSelecionar;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppCores.gradienteMarinho),
      child: SizedBox(
        width: recolhido ? _larguraRecolhido : _larguraExpandido,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Cabecalho(recolhido: recolhido, onAlternar: onAlternar),
              const SizedBox(height: 16),
              for (var i = 0; i < _destinos.length; i++)
                _ItemMenu(
                  destino: _destinos[i],
                  recolhido: recolhido,
                  selecionado: i == selecionado,
                  onTap: () => onSelecionar(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const new({required this.recolhido, required this.onAlternar});

  final bool recolhido;
  final VoidCallback onAlternar;

  @override
  Widget build(BuildContext context) {
    final botao = IconButton(
      tooltip: recolhido ? 'Expandir menu' : 'Recolher menu',
      color: Colors.white,
      onPressed: onAlternar,
      icon: Icon(recolhido ? Icons.menu : Icons.menu_open),
    );
    const logo = _Logo();

    if (recolhido) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(children: [botao, const SizedBox(height: 8), logo]),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
      child: Row(
        children: [
          logo,
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Obrigações',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          botao,
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppCores.gradienteLaranja,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Icon(
          Icons.fact_check_outlined,
          size: 24,
          color: AppCores.marinhoEscuro,
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const new({
    required this.destino,
    required this.recolhido,
    required this.selecionado,
    required this.onTap,
  });

  final _Destino destino;
  final bool recolhido;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? AppCores.marinhoEscuro : Colors.white70;
    final conteudo = Row(
      children: [
        const SizedBox(width: 14),
        Icon(destino.icone, color: cor),
        if (!recolhido) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              destino.rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: cor,
                fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Tooltip(
        message: recolhido ? destino.rotulo : '',
        child: Material(
          color: selecionado ? AppCores.laranja : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            hoverColor: Colors.white10,
            child: SizedBox(height: 48, child: conteudo),
          ),
        ),
      ),
    );
  }
}
