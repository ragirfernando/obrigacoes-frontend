import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';

const erroPeriodoInvertido =
    'A data final deve ser igual ou posterior à inicial';

class CampoData extends StatelessWidget {
  const new({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.onChanged,
    this.erro,
    this.primeiraData,
  });

  final String rotulo;
  final DateTime? valor;
  final ValueChanged<DateTime?> onChanged;
  final String? erro;

  /// Primeiro dia que o calendário permite escolher (padrão: 01/01/2000).
  final DateTime? primeiraData;

  Future<void> _escolher(BuildContext context) async {
    final agora = DateTime.now();
    final primeira = primeiraData ?? DateTime(2000);
    final inicial = valor ?? agora;
    final escolhida = await showDatePicker(
      context: context,
      // O calendário exige a data inicial dentro do intervalo permitido.
      initialDate: inicial.isBefore(primeira) ? primeira : inicial,
      firstDate: primeira,
      lastDate: DateTime(agora.year + 1, 12, 31),
      helpText: rotulo,
    );
    if (escolhida != null) onChanged(escolhida);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _escolher(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: rotulo,
          errorText: erro,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
          suffixIcon: valor == null
              ? null
              : IconButton(
                  tooltip: 'Limpar $rotulo',
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () => onChanged(null),
                ),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        child: Text(
          valor == null ? 'dd/mm/aaaa' : dataBr(valor!),
          style: valor == null
              ? TextStyle(color: Theme.of(context).hintColor)
              : null,
        ),
      ),
    );
  }
}
