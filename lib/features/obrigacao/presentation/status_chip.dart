import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

class StatusChip extends StatelessWidget {
  const new(this.status, {super.key});

  final StatusObrigacao status;

  @override
  Widget build(BuildContext context) {
    final (cor, icone) = switch (status) {
      StatusObrigacao.pendente => (AppCores.bronze, Icons.schedule),
      StatusObrigacao.emAndamento => (AppCores.marinho, Icons.autorenew),
      StatusObrigacao.concluida => (Colors.green.shade800, Icons.check_circle),
    };
    return Chip(
      avatar: Icon(icone, size: 16, color: cor),
      label: Text(status.rotulo),
      backgroundColor: cor.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: cor, fontWeight: FontWeight.w600),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
