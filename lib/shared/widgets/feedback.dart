import 'package:material_ui/material_ui.dart';

void mostrarSucesso(BuildContext context, String mensagem) =>
    _mostrar(context, mensagem, erro: false);

void mostrarErro(BuildContext context, String mensagem) =>
    _mostrar(context, mensagem, erro: true);

/// Aviso no canto superior direito. O `SnackBar` só nasce embaixo, então a
/// margem inferior empurra o aviso até o topo da tela.
void _mostrar(BuildContext context, String mensagem, {required bool erro}) {
  final cores = Theme.of(context).colorScheme;
  final tela = MediaQuery.sizeOf(context);
  const larguraMaxima = 420.0;
  const margem = 16.0;
  const alturaAviso = 56.0;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          mensagem,
          style: TextStyle(color: erro ? cores.onErrorContainer : null),
        ),
        backgroundColor: erro ? cores.errorContainer : null,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          top: margem,
          right: margem,
          left: (tela.width - larguraMaxima - margem).clamp(margem, tela.width),
          bottom: (tela.height - alturaAviso - margem).clamp(0, tela.height),
        ),
        dismissDirection: DismissDirection.up,
        showCloseIcon: true,
        duration: Duration(seconds: erro ? 8 : 4),
      ),
    );
}

Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  required String confirmar,
}) async {
  final resultado = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: Text(confirmar),
        ),
      ],
    ),
  );
  return resultado ?? false;
}
