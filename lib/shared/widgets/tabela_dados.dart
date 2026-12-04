import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';

class TabelaDados extends StatelessWidget {
  const new({required this.colunas, required this.linhas, super.key});

  final List<DataColumn> colunas;
  final List<DataRow> linhas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return LayoutBuilder(
      builder: (context, restricoes) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: restricoes.maxWidth),
          child: DataTable(
            columns: colunas,
            rows: linhas,
            headingRowColor: const WidgetStatePropertyAll(AppCores.fundo),
            headingTextStyle: tema.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppCores.marinhoEscuro,
            ),
            dividerThickness: 1,
            columnSpacing: 24,
            horizontalMargin: 16,
            dataRowMinHeight: 52,
            dataRowMaxHeight: 60,
          ),
        ),
      ),
    );
  }
}

class AcoesLinha extends StatelessWidget {
  const new({
    required this.ativo,
    required this.onEditar,
    required this.onAlternar,
    super.key,
  });

  static const _verde = Color(0xFF2E7D32);

  final bool ativo;
  final VoidCallback onEditar;
  final VoidCallback onAlternar;

  @override
  Widget build(BuildContext context) {
    final vermelho = Theme.of(context).colorScheme.error;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BotaoAcao(
          tooltip: 'Editar',
          icone: Icons.edit_outlined,
          cor: AppCores.marinho,
          onPressed: onEditar,
        ),
        const SizedBox(width: 8),
        BotaoAcao(
          tooltip: ativo ? 'Inativar' : 'Ativar',
          icone: ativo ? Icons.block : Icons.check_circle_outline,
          cor: ativo ? vermelho : _verde,
          onPressed: onAlternar,
        ),
      ],
    );
  }
}

class BotaoAcao extends StatelessWidget {
  const new({
    required this.tooltip,
    required this.icone,
    required this.cor,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icone;
  final Color cor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icone, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: cor,
        backgroundColor: cor.withValues(alpha: 0.1),
        hoverColor: cor.withValues(alpha: 0.18),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }
}
