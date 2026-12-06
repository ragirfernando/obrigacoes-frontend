String _dois(int n) => n.toString().padLeft(2, '0');

String dataIso(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-${_dois(data.month)}-'
    '${_dois(data.day)}';

String dataBr(DateTime data) =>
    '${_dois(data.day)}/${_dois(data.month)}/'
    '${data.year.toString().padLeft(4, '0')}';

String dataHoraBr(DateTime data) =>
    '${dataBr(data)} ${_dois(data.hour)}:${_dois(data.minute)}';

/// O dia de hoje, sem a hora.
DateTime hoje() {
  final agora = DateTime.now();
  return DateTime(agora.year, agora.month, agora.day);
}

bool anteriorAHoje(DateTime data) =>
    DateTime(data.year, data.month, data.day).isBefore(hoje());

bool periodoInvertido(DateTime? de, DateTime? ate) =>
    de != null &&
    ate != null &&
    DateTime(
      ate.year,
      ate.month,
      ate.day,
    ).isBefore(DateTime(de.year, de.month, de.day));
