abstract final class Validadores {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _naoDigito = RegExp(r'\D');

  /// [mensagem] completa (ex.: "A razão social é obrigatória"), pois a
  /// concordância de gênero varia conforme o campo.
  static String? obrigatorio(String? valor, {required String mensagem}) =>
      (valor == null || valor.trim().isEmpty) ? mensagem : null;

  static String? tamanhoMaximo(
    String? valor, {
    required int maximo,
    required String campo,
  }) => (valor != null && valor.trim().length > maximo)
      ? '$campo deve ter no máximo $maximo caracteres'
      : null;

  static String? email(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    return _email.hasMatch(valor.trim()) ? null : 'E-mail inválido';
  }

  static String? cnpj(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    return cnpjValido(valor) ? null : 'CNPJ inválido';
  }

  static bool cnpjValido(String valor) {
    final digitos = valor.replaceAll(_naoDigito, '');
    if (digitos.length != 14) return false;
    if (RegExp(r'^(\d)\1{13}$').hasMatch(digitos)) return false;

    final numeros = digitos.split('').map(int.parse).toList();
    int digitoVerificador(int quantidade) {
      final pesos = quantidade == 12
          ? const [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
          : const [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
      var soma = 0;
      for (var i = 0; i < quantidade; i++) {
        soma += numeros[i] * pesos[i];
      }
      final resto = soma % 11;
      return resto < 2 ? 0 : 11 - resto;
    }

    return digitoVerificador(12) == numeros[12] &&
        digitoVerificador(13) == numeros[13];
  }

  static String? Function(String?) combinar(
    List<String? Function(String?)> validadores,
  ) => (valor) {
    for (final validar in validadores) {
      final erro = validar(valor);
      if (erro != null) return erro;
    }
    return null;
  };
}
