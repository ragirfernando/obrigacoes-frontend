import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

/// Uma mudança de status da obrigação. Na criação, [statusAnterior] é nulo.
class HistoricoStatus {
  const new({
    required this.statusNovo,
    required this.alteradoEm,
    this.statusAnterior,
  });

  factory fromJson(Map<String, dynamic> json) => HistoricoStatus(
    statusAnterior: json['statusAnterior'] == null
        ? null
        : StatusObrigacao.fromJson(json['statusAnterior']),
    statusNovo: StatusObrigacao.fromJson(json['statusNovo']),
    alteradoEm: DateTime.parse(json['alteradoEm'] as String).toLocal(),
  );

  final StatusObrigacao? statusAnterior;
  final StatusObrigacao statusNovo;
  final DateTime alteradoEm;
}

/// Quando cada etapa do fluxo foi alcançada. Se houver mais de um registro para
/// a mesma etapa, vale o mais recente.
Map<StatusObrigacao, DateTime> datasPorEtapa(List<HistoricoStatus> historico) =>
    {for (final h in historico) h.statusNovo: h.alteradoEm};
