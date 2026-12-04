import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';

class FormularioDialog extends StatelessWidget {
  const new({
    required this.titulo,
    required this.icone,
    required this.child,
    required this.onSalvar,
    this.salvando = false,
    this.erro,
    this.extraCabecalho,
    super.key,
  });

  final String titulo;
  final IconData icone;
  final Widget child;
  final VoidCallback onSalvar;
  final bool salvando;

  final String? erro;

  final Widget? extraCabecalho;

  void _cancelar(BuildContext context) => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return PopScope(
      canPop: !salvando,
      child: Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 12, 12),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppCores.laranja.withValues(alpha: 0.2),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(icone, color: AppCores.marinho),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        titulo,
                        style: tema.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppCores.marinhoEscuro,
                        ),
                      ),
                    ),
                    if (extraCabecalho != null) ...[
                      extraCabecalho!,
                      const SizedBox(width: 4),
                    ],
                    IconButton(
                      tooltip: 'Fechar',
                      onPressed: salvando ? null : () => _cancelar(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (erro != null) ...[
                        _AvisoErro(erro!),
                        const SizedBox(height: 16),
                      ],
                      child,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: salvando ? null : () => _cancelar(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: salvando ? null : onSalvar,
                      icon: salvando
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Salvar'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvisoErro extends StatelessWidget {
  const new(this.mensagem);

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: cores.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                mensagem,
                style: TextStyle(color: cores.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
