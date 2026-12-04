import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';

class FiltroPainel extends StatelessWidget {
  const new({
    required this.dica,
    required this.buscaController,
    required this.situacao,
    required this.campos,
    required this.onBuscar,
    required this.onSituacao,
    required this.onAplicar,
    required this.onLimpar,
    super.key,
  });

  final String dica;
  final TextEditingController buscaController;
  final Situacao? situacao;
  final List<Widget> campos;

  final VoidCallback onBuscar;
  final ValueChanged<Situacao?> onSituacao;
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
    final campoSituacao = DropdownButtonFormField<Situacao?>(
      // Recria o campo quando a situação muda por fora (ex.: Limpar).
      key: ValueKey(situacao),
      initialValue: situacao,
      onChanged: onSituacao,
      decoration: const InputDecoration(
        labelText: 'Situação',
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: const [
        DropdownMenuItem(child: Text('Todas')),
        DropdownMenuItem(value: Situacao.ativo, child: Text('Ativo')),
        DropdownMenuItem(value: Situacao.inativo, child: Text('Inativo')),
      ],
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
                    children: [
                      busca,
                      const SizedBox(height: 16),
                      campoSituacao,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: busca),
                    const SizedBox(width: 16),
                    SizedBox(width: 220, child: campoSituacao),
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
