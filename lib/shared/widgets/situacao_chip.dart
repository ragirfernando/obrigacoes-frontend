import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';

class SituacaoChip extends StatelessWidget {
  const new(this.situacao, {super.key});

  final Situacao situacao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ativa = situacao.ativa;
    return Chip(
      avatar: Icon(
        ativa ? Icons.check_circle : Icons.block,
        size: 16,
        color: ativa ? Colors.green.shade800 : cores.onSurfaceVariant,
      ),
      label: Text(situacao.rotulo),
      backgroundColor: ativa
          ? Colors.green.shade50
          : cores.surfaceContainerHighest,
      labelStyle: TextStyle(
        color: ativa ? Colors.green.shade900 : cores.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
