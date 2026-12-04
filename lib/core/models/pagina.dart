class Pagina<T> {
  const new({
    required this.conteudo,
    required this.pagina,
    required this.tamanho,
    required this.totalElementos,
    required this.totalPaginas,
  });

  factory fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) converterItem,
  ) {
    final itens = (json['conteudo'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return Pagina(
      conteudo: itens.map(converterItem).toList(growable: false),
      pagina: json['pagina'] as int? ?? 0,
      tamanho: json['tamanho'] as int? ?? itens.length,
      totalElementos: json['totalElementos'] as int? ?? itens.length,
      totalPaginas: json['totalPaginas'] as int? ?? 1,
    );
  }

  final List<T> conteudo;

  final int pagina;
  final int tamanho;
  final int totalElementos;
  final int totalPaginas;

  bool get vazia => conteudo.isEmpty;
  bool get temAnterior => pagina > 0;
  bool get temProxima => pagina + 1 < totalPaginas;

  int get primeiroItem => vazia ? 0 : pagina * tamanho + 1;

  int get ultimoItem => vazia ? 0 : pagina * tamanho + conteudo.length;
}
