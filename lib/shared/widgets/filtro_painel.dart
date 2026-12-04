import 'package:material_ui/material_ui.dart';

class FiltroPainel extends StatelessWidget {
  const new({
    required this.dica,
    required this.buscaController,
    required this.seletor,
    required this.campos,
    required this.onBuscar,
    required this.onAplicar,
    required this.onLimpar,
    super.key,
  });

  final String dica;
  final TextEditingController buscaController;
  final Widget seletor;
  final List<Widget> campos;

  final VoidCallback onBuscar;
  final VoidCallback onAplicar;
  final VoidCallback onLimpar;

  void _limparBusca() {
    buscaController.clear();
    onBuscar();
  }

  @override
  Widget build(BuildContext context) {
    final busca = TextField(
      controller: buscaController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onBuscar(),
      decoration: InputDecoration(
        hintText: dica,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Limpar busca',
          icon: const Icon(Icons.clear),
          onPressed: _limparBusca,
        ),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, restricoes) {
                if (restricoes.maxWidth < 520) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [busca, const SizedBox(height: 16), seletor],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: busca),
                    const SizedBox(width: 16),
                    SizedBox(width: 220, child: seletor),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _Grade(campos: campos),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onLimpar, child: const Text('Limpar')),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onAplicar,
                  icon: const Icon(Icons.check),
                  label: const Text('Aplicar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Grade extends StatelessWidget {
  const new({required this.campos});

  final List<Widget> campos;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricoes) {
        const espaco = 16.0;
        final largura = restricoes.maxWidth;
        final colunas = largura < 520
            ? 1
            : largura < 900
            ? 2
            : campos.length.clamp(1, 4);
        final tamanho = (largura - espaco * (colunas - 1)) / colunas;
        return Wrap(
          spacing: espaco,
          runSpacing: 16,
          children: [
            for (final c in campos) SizedBox(width: tamanho, child: c),
          ],
        );
      },
    );
  }
}

class SelectFiltro<T> extends StatelessWidget {
  const new({
    required this.rotulo,
    required this.valor,
    required this.opcoes,
    required this.onChanged,
    this.rotuloTodos = 'Todos',
    super.key,
  });

  final String rotulo;
  final T? valor;
  final List<(T, String)> opcoes;
  final ValueChanged<T?> onChanged;
  final String rotuloTodos;

  @override
  Widget build(BuildContext context) {
    final existe = opcoes.any((o) => o.$1 == valor);
    return DropdownButtonFormField<T?>(
      key: ValueKey((valor, opcoes.length)),
      initialValue: existe ? valor : null,
      isExpanded: true,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: rotulo,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      items: [
        DropdownMenuItem<T?>(child: Text(rotuloTodos)),
        for (final (valor, texto) in opcoes)
          DropdownMenuItem<T?>(
            value: valor,
            child: Text(texto, overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}
