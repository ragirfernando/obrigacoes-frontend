import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';

class ArquivoEscolhido {
  const new(this.nome, this.bytes);

  final String nome;
  final Uint8List bytes;
}

Future<List<ArquivoEscolhido>> escolherArquivos() async {
  final arquivos = await FilePicker.pickFiles();
  return [
    for (final arquivo in arquivos)
      ArquivoEscolhido(arquivo.name, await arquivo.readAsBytes()),
  ];
}
