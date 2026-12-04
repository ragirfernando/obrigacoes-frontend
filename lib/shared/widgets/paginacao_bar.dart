import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/models/pagina.dart';

class PaginacaoBar extends StatelessWidget {
  const new({required this.pagina, required this.onMudar, super.key});

  final Pagina<dynamic> pagina;
  final ValueChanged<int> onMudar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          pagina.vazia
              ? '0 registros'
              : '${pagina.primeiroItem}–${pagina.ultimoItem} '
                    'de ${pagina.totalElementos}',
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Página anterior',
          onPressed: pagina.temAnterior
              ? () => onMudar(pagina.pagina - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Próxima página',
          onPressed: pagina.temProxima
              ? () => onMudar(pagina.pagina + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
