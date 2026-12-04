enum StatusObrigacao {
  pendente('PENDENTE', 'Pendente'),
  emAndamento('EM_ANDAMENTO', 'Em andamento'),
  concluida('CONCLUIDA', 'Concluída');

  new(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  StatusObrigacao? get proximo =>
      index + 1 < values.length ? values[index + 1] : null;

  bool get finalizada => proximo == null;

  static StatusObrigacao fromJson(Object? valor) => values.firstWhere(
    (status) => status.valor == valor,
    orElse: () => throw FormatException('Status desconhecido: $valor'),
  );
}
