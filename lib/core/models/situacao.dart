/// Registros inativos continuam consultáveis, mas não podem ser usados em
/// novas atribuições (regra garantida pelo backend).
enum Situacao {
  ativo('ATIVO', 'Ativo'),
  inativo('INATIVO', 'Inativo');

  new(this.valor, this.rotulo);

  final String valor;

  final String rotulo;

  bool get ativa => this == ativo;

  static Situacao fromJson(Object? valor) => values.firstWhere(
    (situacao) => situacao.valor == valor,
    orElse: () => throw FormatException('Situação desconhecida: $valor'),
  );
}
