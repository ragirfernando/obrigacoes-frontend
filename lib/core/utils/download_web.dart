import 'package:web/web.dart' as web;

void baixarArquivo(String url) {
  web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = ''
    ..click()
    ..remove();
}
