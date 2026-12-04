import 'package:flutter/services.dart';

final _naoDigito = RegExp(r'\D');

String somenteDigitosCnpj(String valor) => valor.replaceAll(_naoDigito, '');

String formatarCnpj(String valor) {
  final digitos = somenteDigitosCnpj(valor);
  final limitado = digitos.length > 14 ? digitos.substring(0, 14) : digitos;
  final buffer = StringBuffer();
  for (var i = 0; i < limitado.length; i++) {
    if (i == 2 || i == 5) buffer.write('.');
    if (i == 8) buffer.write('/');
    if (i == 12) buffer.write('-');
    buffer.write(limitado[i]);
  }
  return buffer.toString();
}

class CnpjInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final texto = formatarCnpj(newValue.text);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
